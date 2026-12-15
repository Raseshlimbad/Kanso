import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/kanso_appearance.dart';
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

/// Precision structured journal modes.
const List<({String title, String subtitle, IconData icon, String template})>
_journalTemplates = [
  (
    title: 'Check-in',
    subtitle: 'Notice how you feel and where your focus is',
    icon: Icons.wb_twilight_rounded,
    template:
        'Energy & mood right now:\n\nWhere my attention is going:\n\nOne thing that matters most today:\n',
  ),
  (
    title: 'Sort thoughts',
    subtitle: 'Write freely. Order comes after.',
    icon: Icons.sort_rounded,
    template:
        'What is taking up mental space:\n\nWhat I can control right now:\n\nWhat I can let go of:\n',
  ),
  (
    title: 'Decision',
    subtitle: 'What you decided, and why. Read it back later.',
    icon: Icons.alt_route_rounded,
    template:
        'Decision:\n\nWhy this choice makes sense:\n\nWhat I expect to happen next:\n',
  ),
  (
    title: 'Reflection',
    subtitle: 'Understand a moment. Keep what matters.',
    icon: Icons.auto_awesome_outlined,
    template:
        'Highlight of today:\n\nWhat challenged me:\n\nLesson to carry into tomorrow:\n',
  ),
  (
    title: 'Free writing',
    subtitle: 'Unstructured thoughts to clear your head',
    icon: Icons.edit_outlined,
    template: '',
  ),
];

const List<({String text, String author})> _dailyQuotes = [
  (
    text:
        'Wealth consists not in having great possessions, but in having few wants.',
    author: 'Epictetus',
  ),
  (
    text:
        'You have power over your mind — not outside events. Realize this, and you will find strength.',
    author: 'Marcus Aurelius',
  ),
  (
    text: 'We suffer more often in imagination than in reality.',
    author: 'Seneca',
  ),
  (
    text:
        'Waste no more time arguing about what a good person should be. Be one.',
    author: 'Marcus Aurelius',
  ),
  (
    text:
        'First say to yourself what you would be; and then do what you have to do.',
    author: 'Epictetus',
  ),
  (
    text:
        'It is not that we have a short time to live, but that we waste much of it.',
    author: 'Seneca',
  ),
  (
    text:
        'The happiness of your life depends upon the quality of your thoughts.',
    author: 'Marcus Aurelius',
  ),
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

  void _applyTemplate({required String title, required String template}) {
    if (_titleController.text.trim().isEmpty && title != 'Free writing') {
      _titleController.text = title;
    }
    if (template.isNotEmpty) {
      _insertPrompt(template.trim());
    } else {
      _scheduleAutoSave();
    }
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
    final palette = context.kanso;
    final selectedDateKey = ref.watch(selectedJournalDateProvider);
    final asyncState = ref.watch(journalControllerProvider);
    final selectedDate = DateKey.parse(selectedDateKey);
    final todayKey = DateKey.today();
    final isToday = selectedDateKey == todayKey;
    final quote = _dailyQuotes[selectedDate.day % _dailyQuotes.length];

    return Scaffold(
      appBar: AppBar(
        title: const Text('journal.'),
        actions: [
          if (!isToday)
            TextButton(
              onPressed: () => unawaited(_switchDate(todayKey)),
              child: const Text('Today'),
            ),
          IconButton(
            tooltip: 'Journal templates',
            icon: const Icon(Icons.post_add_rounded),
            onPressed: () => unawaited(_showTemplatesSheet()),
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

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 118),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () => unawaited(_pickDate(selectedDate)),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 2,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        headerDate,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineMedium
                                            ?.copyWith(fontSize: 20),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 20,
                                      color: palette.textSecondary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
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
                        setState(
                          () => _showHabitsSnapshot = !_showHabitsSnapshot,
                        );
                        unawaited(_persistNow());
                      },
                      onToggleShowIdeas: () {
                        setState(
                          () => _showIdeasSnapshot = !_showIdeasSnapshot,
                        );
                        unawaited(_persistNow());
                      },
                      onInsertSummaryIntoJournal:
                          () => _insertDaySnapshotSummary(viewState.snapshot),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'HOW DID TODAY FEEL?',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (final mood in _moodOptions)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 3,
                              ),
                              child: _MoodTile(
                                mood: mood,
                                selected: _moodScore == mood.score,
                                onTap: () {
                                  setState(() {
                                    _moodScore =
                                        _moodScore == mood.score
                                            ? null
                                            : mood.score;
                                  });
                                  unawaited(_persistNow());
                                },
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
                            backgroundColor: palette.bgCard,
                            side: BorderSide(color: palette.borderHairline),
                            onPressed: () => _insertPrompt(prompt),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextField(
                              controller: _titleController,
                              textCapitalization: TextCapitalization.sentences,
                              onChanged: (_) => _scheduleAutoSave(),
                              style: Theme.of(context).textTheme.titleLarge,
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
                              style: Theme.of(context).textTheme.bodyLarge,
                              decoration: const InputDecoration(
                                hintText:
                                    'Reflect on your day, habits, or ideas…',
                                border: InputBorder.none,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Text(
                                  '$words ${words == 1 ? 'word' : 'words'}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: palette.textMuted,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    side: BorderSide(
                                      color: palette.borderHairline,
                                    ),
                                  ),
                                  onPressed: () {
                                    final current =
                                        ref
                                            .read(appearanceControllerProvider)
                                            .fontStyle;
                                    final next =
                                        KansoFontStyle.values[(current.index +
                                                1) %
                                            KansoFontStyle.values.length];
                                    unawaited(
                                      ref
                                          .read(
                                            appearanceControllerProvider
                                                .notifier,
                                          )
                                          .setFontStyle(next),
                                    );
                                  },
                                  child: const Text(
                                    'Aa',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: palette.primary,
                                    foregroundColor: palette.onPrimary,
                                  ),
                                  onPressed:
                                      _isSaving
                                          ? null
                                          : () => unawaited(_persistNow()),
                                  icon: const Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                  ),
                                  label: const Text('Save'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Editorial editorial daily quote card
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 18,
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Q U O T E',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              quote.text,
                              textAlign: TextAlign.center,
                              style: Theme.of(
                                context,
                              ).textTheme.titleMedium?.copyWith(height: 1.45),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              quote.author,
                              style: TextStyle(
                                fontSize: 12,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showTemplatesSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final palette = sheetContext.kanso;
        final maxSheetHeight = MediaQuery.sizeOf(sheetContext).height * 0.85;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxSheetHeight),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: palette.borderHairline,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      'new entry.',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final item in _journalTemplates)
                            ListTile(
                              leading: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: palette.bgSubtle,
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Icon(
                                  item.icon,
                                  size: 20,
                                  color: palette.textPrimary,
                                ),
                              ),
                              title: Text(
                                item.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                item.subtitle,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: palette.textSecondary,
                                ),
                              ),
                              onTap: () {
                                Navigator.of(sheetContext).pop();
                                _applyTemplate(
                                  title: item.title,
                                  template: item.template,
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
      builder: (sheetContext) {
        final palette = sheetContext.kanso;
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
                      color: palette.borderHairline,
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
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'No past journal entries yet.',
                      style: TextStyle(color: palette.textSecondary),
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
                        final iconColor = palette.resolveAccent(
                          mood?.color ?? KansoColors.softLavender,
                        );

                        return ListTile(
                          leading: Icon(
                            mood?.icon ?? Icons.book_outlined,
                            color: iconColor,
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
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.textSecondary,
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

class _MoodTile extends StatelessWidget {
  const _MoodTile({
    required this.mood,
    required this.selected,
    required this.onTap,
  });

  final _MoodOption mood;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final accent = palette.resolveAccent(mood.color);
    final bg =
        selected
            ? (palette.isMonochrome
                ? palette.invertedSurface
                : accent.withValues(alpha: palette.isDark ? 0.22 : 0.14))
            : palette.bgCard;
    final fg =
        selected
            ? (palette.isMonochrome ? palette.onInvertedSurface : accent)
            : palette.textSecondary;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? accent : palette.borderHairline),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(mood.icon, size: 20, color: fg),
            const SizedBox(height: 4),
            Text(
              mood.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SaveStatusPill extends StatelessWidget {
  const _SaveStatusPill({required this.isSaving, required this.hasUnsaved});

  final bool isSaving;
  final bool hasUnsaved;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final label = isSaving ? 'Saving…' : (hasUnsaved ? 'Editing' : 'Saved');
    final color =
        isSaving || hasUnsaved
            ? palette.resolveAccent(KansoColors.buttercream)
            : palette.primary;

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
