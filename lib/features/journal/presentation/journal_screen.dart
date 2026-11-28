import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/kanso_colors.dart';
import '../../../core/utils/date_key.dart';
import '../domain/journal_entry.dart';
import 'journal_controller.dart';
import 'widgets/day_snapshot_card.dart';

class _MoodOption {
  const _MoodOption({
    required this.score,
    required this.label,
    required this.icon,
    required this.color,
  });

  final int score;
  final String label;
  final IconData icon;
  final Color color;
}

const List<_MoodOption> _moodOptions = [
  _MoodOption(
    score: 1,
    label: 'Rough',
    icon: Icons.sentiment_very_dissatisfied_rounded,
    color: KansoColors.blushRose,
  ),
  _MoodOption(
    score: 2,
    label: 'Low',
    icon: Icons.sentiment_dissatisfied_rounded,
    color: KansoColors.warmPeach,
  ),
  _MoodOption(
    score: 3,
    label: 'Steady',
    icon: Icons.sentiment_neutral_rounded,
    color: KansoColors.buttercream,
  ),
  _MoodOption(
    score: 4,
    label: 'Good',
    icon: Icons.sentiment_satisfied_rounded,
    color: KansoColors.powderSky,
  ),
  _MoodOption(
    score: 5,
    label: 'Great',
    icon: Icons.sentiment_very_satisfied_rounded,
    color: KansoColors.matchaSage,
  ),
];

const List<String> _guidedPrompts = [
  'What gave me energy today?',
  'One win worth remembering',
  'What slowed me down?',
  'Tomorrow’s #1 focus',
  'Grateful for…',
];

class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  String? _loadedDateKey;
  int? _moodScore;
  bool _showHabitsSnapshot = true;
  bool _showIdeasSnapshot = true;
  bool _isSaving = false;
  bool _hasUnsavedChanges = false;
  Timer? _autoSaveTimer;

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _syncFromState(JournalViewState viewState) {
    if (_loadedDateKey == viewState.selectedDateKey) return;
    _autoSaveTimer?.cancel();
    _loadedDateKey = viewState.selectedDateKey;
    final entry = viewState.snapshot.entry;
    _titleController.text = entry?.title ?? '';
    _bodyController.text = entry?.bodyMarkdown ?? '';
    _moodScore = entry?.moodScore;
    _showHabitsSnapshot = entry?.showHabitsSnapshot ?? true;
    _showIdeasSnapshot = entry?.showIdeasSnapshot ?? true;
    _hasUnsavedChanges = false;
  }

  void _scheduleAutoSave() {
    setState(() => _hasUnsavedChanges = true);
    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      unawaited(_persistNow());
    });
  }

  Future<void> _persistNow() async {
    final dateKey = _loadedDateKey;
    if (dateKey == null) return;
    _autoSaveTimer?.cancel();
    if (mounted) setState(() => _isSaving = true);

    await ref
        .read(journalControllerProvider.notifier)
        .saveEntry(
          dateKey: dateKey,
          moodScore: _moodScore,
          title: _titleController.text.trim(),
          bodyMarkdown: _bodyController.text,
          showHabitsSnapshot: _showHabitsSnapshot,
          showIdeasSnapshot: _showIdeasSnapshot,
        );

    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _hasUnsavedChanges = false;
    });
  }

  Future<void> _switchDate(String targetDateKey) async {
    if (_hasUnsavedChanges) {
      await _persistNow();
    }
    _loadedDateKey = null;
    ref.read(selectedJournalDateProvider.notifier).state = targetDateKey;
  }

  void _insertPrompt(String prompt) {
    final existing = _bodyController.text;
    final prefix =
        existing.trim().isEmpty
            ? ''
            : (existing.endsWith('\n\n') ? '' : '\n\n');
    final nextText = '$existing$prefix$prompt\n';
    _bodyController.text = nextText;
    _bodyController.selection = TextSelection.fromPosition(
      TextPosition(offset: nextText.length),
    );
    _scheduleAutoSave();
  }

  void _insertDaySnapshotSummary(DailyJournalSnapshot snapshot) {
    final buffer = StringBuffer();
    if (snapshot.habits.isNotEmpty) {
      buffer.writeln(
        'Habits (${snapshot.completedHabitCount}/${snapshot.habits.length}):',
      );
      for (final item in snapshot.habits) {
        final mark = item.isCompleted ? '✓' : '○';
        final noteSuffix = item.hasNote ? ' — "${item.log!.note}"' : '';
        buffer.writeln('• $mark ${item.habit.name}$noteSuffix');
      }
    }
    if (snapshot.ideas.isNotEmpty) {
      if (buffer.isNotEmpty) buffer.writeln();
      buffer.writeln('Ideas captured:');
      for (final idea in snapshot.ideas) {
        buffer.writeln('• ${idea.title}');
      }
    }

    final snippet = buffer.toString().trim();
    if (snippet.isEmpty) return;

    final existing = _bodyController.text;
    final prefix =
        existing.trim().isEmpty
            ? ''
            : (existing.endsWith('\n\n') ? '' : '\n\n');
    final nextText = '$existing$prefix$snippet\n';
    _bodyController.text = nextText;
    _bodyController.selection = TextSelection.fromPosition(
      TextPosition(offset: nextText.length),
    );
    _scheduleAutoSave();
  }

  int _wordCount(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return 0;
    return trimmed.split(RegExp(r'\s+')).length;
  }

  @override
  Widget build(BuildContext context) {
    final selectedDateKey = ref.watch(selectedJournalDateProvider);
    final asyncState = ref.watch(journalControllerProvider);
    final selectedDate = DateKey.parse(selectedDateKey);
    final todayKey = DateKey.today();
    final isToday = selectedDateKey == todayKey;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Journal'),
        actions: [
          if (!isToday)
            TextButton(
              onPressed: () => unawaited(_switchDate(todayKey)),
              child: const Text('Today'),
            ),
          IconButton(
            tooltip: 'Journal history',
            icon: const Icon(Icons.history_rounded),
            onPressed: () {
              final entries = asyncState.valueOrNull?.recentEntries ?? const [];
              unawaited(_showHistorySheet(entries));
            },
          ),
          IconButton(
            tooltip: 'Pick date',
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: () => unawaited(_pickDate(selectedDate)),
          ),
          IconButton(
            tooltip: 'Previous day',
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: () {
              final prev = selectedDate.subtract(const Duration(days: 1));
              unawaited(_switchDate(DateKey.fromDate(prev)));
            },
          ),
          IconButton(
            tooltip: 'Next day',
            icon: const Icon(Icons.chevron_right_rounded),
            onPressed:
                isToday
                    ? null
                    : () {
                      final next = selectedDate.add(const Duration(days: 1));
                      unawaited(_switchDate(DateKey.fromDate(next)));
                    },
          ),
        ],
      ),
      body: SafeArea(
        child: asyncState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error:
              (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Could not load journal: $error'),
                ),
              ),
          data: (viewState) {
            _syncFromState(viewState);
            final headerDate = DateFormat(
              'EEEE, MMM d, y',
            ).format(selectedDate);
            final words = _wordCount(_bodyController.text);

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
              children: [
                Row(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => unawaited(_pickDate(selectedDate)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              headerDate,
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(fontSize: 20),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 20,
                              color: KansoColors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    _SaveStatusPill(
                      isSaving: _isSaving,
                      hasUnsaved: _hasUnsavedChanges,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                DaySnapshotCard(
                  snapshot: viewState.snapshot,
                  showHabits: _showHabitsSnapshot,
                  showIdeas: _showIdeasSnapshot,
                  onToggleShowHabits: () {
                    setState(() => _showHabitsSnapshot = !_showHabitsSnapshot);
                    unawaited(_persistNow());
                  },
                  onToggleShowIdeas: () {
                    setState(() => _showIdeasSnapshot = !_showIdeasSnapshot);
                    unawaited(_persistNow());
                  },
                  onInsertSummaryIntoJournal:
                      () => _insertDaySnapshotSummary(viewState.snapshot),
                ),
                const SizedBox(height: 16),
                const Text(
                  'HOW DID TODAY FEEL?',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 0.9,
                    fontWeight: FontWeight.w600,
                    color: KansoColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final mood in _moodOptions)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              setState(() {
                                _moodScore =
                                    _moodScore == mood.score
                                        ? null
                                        : mood.score;
                              });
                              unawaited(_persistNow());
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color:
                                    _moodScore == mood.score
                                        ? mood.color.withValues(alpha: 0.22)
                                        : KansoColors.bgCard,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color:
                                      _moodScore == mood.score
                                          ? mood.color
                                          : KansoColors.borderHairline,
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    mood.icon,
                                    size: 20,
                                    color:
                                        _moodScore == mood.score
                                            ? mood.color
                                            : KansoColors.textSecondary,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    mood.label,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight:
                                          _moodScore == mood.score
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                      color:
                                          _moodScore == mood.score
                                              ? mood.color
                                              : KansoColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _guidedPrompts.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final prompt = _guidedPrompts[index];
                      return ActionChip(
                        label: Text(
                          prompt,
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor: KansoColors.bgCard,
                        side: const BorderSide(
                          color: KansoColors.borderHairline,
                        ),
                        onPressed: () => _insertPrompt(prompt),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _titleController,
                          textCapitalization: TextCapitalization.sentences,
                          onChanged: (_) => _scheduleAutoSave(),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Entry title (optional)',
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                        const Divider(height: 20),
                        TextField(
                          controller: _bodyController,
                          minLines: 8,
                          maxLines: null,
                          textCapitalization: TextCapitalization.sentences,
                          onChanged: (_) => _scheduleAutoSave(),
                          style: const TextStyle(fontSize: 15, height: 1.55),
                          decoration: const InputDecoration(
                            hintText: 'Reflect on your day, habits, or ideas…',
                            border: InputBorder.none,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text(
                              '$words ${words == 1 ? 'word' : 'words'}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: KansoColors.textMuted,
                              ),
                            ),
                            const Spacer(),
                            FilledButton.tonalIcon(
                              style: FilledButton.styleFrom(
                                backgroundColor: KansoColors.softLavender
                                    .withValues(alpha: 0.2),
                                foregroundColor: KansoColors.softLavender,
                              ),
                              onPressed:
                                  _isSaving
                                      ? null
                                      : () => unawaited(_persistNow()),
                              icon: const Icon(Icons.check_rounded, size: 16),
                              label: const Text('Save'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _pickDate(DateTime current) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isAfter(now) ? now : current,
      firstDate: DateTime(2020, 1, 1),
      lastDate: now,
    );
    if (picked == null) return;
    await _switchDate(DateKey.fromDate(picked));
  }

  Future<void> _showHistorySheet(List<JournalEntry> entries) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: KansoColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: KansoColors.borderHairline,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    'Journal History',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 8),
                if (entries.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'No past journal entries yet.',
                      style: TextStyle(color: KansoColors.textSecondary),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: entries.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        final dateLabel = DateFormat(
                          'EEE, MMM d, yyyy',
                        ).format(DateKey.parse(entry.entryDate));
                        final mood =
                            entry.moodScore != null
                                ? _moodOptions.firstWhere(
                                  (m) => m.score == entry.moodScore,
                                  orElse: () => _moodOptions[2],
                                )
                                : null;

                        return ListTile(
                          leading: Icon(
                            mood?.icon ?? Icons.book_outlined,
                            color: mood?.color ?? KansoColors.softLavender,
                          ),
                          title: Text(
                            entry.title.isNotEmpty ? entry.title : dateLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            entry.bodyMarkdown.isNotEmpty
                                ? '$dateLabel · ${entry.bodyMarkdown.replaceAll('\n', ' ')}'
                                : dateLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: KansoColors.textSecondary,
                            ),
                          ),
                          onTap: () {
                            Navigator.of(sheetContext).pop();
                            unawaited(_switchDate(entry.entryDate));
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SaveStatusPill extends StatelessWidget {
  const _SaveStatusPill({required this.isSaving, required this.hasUnsaved});

  final bool isSaving;
  final bool hasUnsaved;

  @override
  Widget build(BuildContext context) {
    final label = isSaving ? 'Saving…' : (hasUnsaved ? 'Editing' : 'Saved');
    final color =
        isSaving || hasUnsaved
            ? KansoColors.buttercream
            : KansoColors.matchaSage;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 12, color: color)),
      ],
    );
  }
}
