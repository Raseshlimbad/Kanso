import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/utils/date_key.dart';
import '../../domain/journal_entry.dart';
import '../controllers/journal_controller.dart';
import '../controllers/journal_snapshot_controller.dart';
import '../widgets/day_snapshot_card.dart';
import '../widgets/journal_content.dart';
import '../widgets/journal_editor_card.dart';
import '../widgets/journal_history_sheet.dart';
import '../widgets/journal_mood_picker.dart';
import '../widgets/journal_prompt_chips.dart';
import '../widgets/journal_quote_card.dart';
import '../widgets/journal_save_status_pill.dart';
import '../widgets/journal_templates_sheet.dart';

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
    final quote =
        journalDailyQuotes[selectedDate.day % journalDailyQuotes.length];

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
            tooltip: 'Pick date',
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: () => unawaited(_pickDate(selectedDate)),
          ),
          IconButton(
            tooltip: 'Previous day',
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: () {
              final prev = DateKey.addDays(selectedDate, -1);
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
                      final next = DateKey.addDays(selectedDate, 1);
                      unawaited(_switchDate(DateKey.fromDate(next)));
                    },
          ),
          PopupMenuButton<_JournalMenu>(
            tooltip: 'More options',
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (action) {
              switch (action) {
                case _JournalMenu.templates:
                  unawaited(_showTemplatesSheet());
                case _JournalMenu.history:
                  final entries =
                      asyncState.valueOrNull?.recentEntries ?? const [];
                  unawaited(_showHistorySheet(entries));
              }
            },
            itemBuilder:
                (context) => const [
                  PopupMenuItem(
                    value: _JournalMenu.templates,
                    child: ListTile(
                      leading: Icon(Icons.post_add_rounded),
                      title: Text('Templates'),
                    ),
                  ),
                  PopupMenuItem(
                    value: _JournalMenu.history,
                    child: ListTile(
                      leading: Icon(Icons.history_rounded),
                      title: Text('Past entries'),
                    ),
                  ),
                ],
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
                        JournalSaveStatusPill(
                          isSaving: _isSaving,
                          hasUnsaved: _hasUnsavedChanges,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'HOW DID TODAY FEEL?',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 8),
                    JournalMoodPicker(
                      selectedScore: _moodScore,
                      onChanged: (score) {
                        setState(() => _moodScore = score);
                        unawaited(_persistNow());
                      },
                    ),
                    const SizedBox(height: 16),
                    JournalPromptChips(onPick: _insertPrompt),
                    const SizedBox(height: 14),
                    JournalEditorCard(
                      titleController: _titleController,
                      bodyController: _bodyController,
                      wordCount: words,
                      isSaving: _isSaving,
                      onChanged: _scheduleAutoSave,
                      onSave: () => unawaited(_persistNow()),
                    ),
                    const SizedBox(height: 16),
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
                      expanded: ref.watch(journalSnapshotExpandedProvider),
                      onToggleExpanded:
                          () => unawaited(
                            ref
                                .read(journalSnapshotExpandedProvider.notifier)
                                .toggle(),
                          ),
                    ),
                    const SizedBox(height: 16),
                    JournalQuoteCard(quote: quote),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showTemplatesSheet() {
    return showJournalTemplatesSheet(context, onPick: _applyTemplate);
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

  Future<void> _showHistorySheet(List<JournalEntry> entries) {
    return showJournalHistorySheet(
      context,
      entries: entries,
      onOpen: (dateKey) => unawaited(_switchDate(dateKey)),
    );
  }
}

enum _JournalMenu { templates, history }
