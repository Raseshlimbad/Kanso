import 'package:flutter/material.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../habits/domain/habit.dart';
import '../../../habits/presentation/habit_icons.dart';
import '../../../ideas/domain/idea_card.dart';
import '../../domain/journal_entry.dart';

/// Auto-linked visual card surfaced at the top of each Daily Journal entry,
/// combining that day's completed/partial habits, habit notes, and idea cards.
class DaySnapshotCard extends StatefulWidget {
  const DaySnapshotCard({
    super.key,
    required this.snapshot,
    required this.showHabits,
    required this.showIdeas,
    required this.onToggleShowHabits,
    required this.onToggleShowIdeas,
    required this.onInsertSummaryIntoJournal,
  });

  final DailyJournalSnapshot snapshot;
  final bool showHabits;
  final bool showIdeas;
  final VoidCallback onToggleShowHabits;
  final VoidCallback onToggleShowIdeas;
  final VoidCallback onInsertSummaryIntoJournal;

  @override
  State<DaySnapshotCard> createState() => _DaySnapshotCardState();
}

class _DaySnapshotCardState extends State<DaySnapshotCard> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final habits = widget.snapshot.habits;
    final ideas = widget.snapshot.ideas;
    final completedCount = widget.snapshot.completedHabitCount;
    final habitsWithNotes = habits.where((h) => h.hasNote).toList();
    final hasAnyData = habits.isNotEmpty || ideas.isNotEmpty;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => setState(() => _expanded = !_expanded),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: KansoColors.softLavender.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      size: 16,
                      color: KansoColors.softLavender,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Day Snapshot',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '$completedCount/${habits.length} habits • ${ideas.length} ${ideas.length == 1 ? 'idea' : 'ideas'}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: KansoColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (hasAnyData)
                    IconButton(
                      tooltip: 'Insert day summary into reflection',
                      icon: const Icon(
                        Icons.playlist_add_rounded,
                        size: 20,
                        color: KansoColors.softLavender,
                      ),
                      onPressed: widget.onInsertSummaryIntoJournal,
                    ),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: KansoColors.textSecondary,
                  ),
                ],
              ),
            ),
            if (_expanded) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  FilterChip(
                    label: const Text('Habits'),
                    selected: widget.showHabits,
                    selectedColor: KansoColors.matchaSage.withValues(
                      alpha: 0.22,
                    ),
                    onSelected: (_) => widget.onToggleShowHabits(),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Ideas'),
                    selected: widget.showIdeas,
                    selectedColor: KansoColors.warmPeach.withValues(
                      alpha: 0.22,
                    ),
                    onSelected: (_) => widget.onToggleShowIdeas(),
                  ),
                ],
              ),
              if (!hasAnyData)
                const Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text(
                    'Log habits or capture ideas for this day and they will appear here automatically.',
                    style: TextStyle(
                      fontSize: 12,
                      color: KansoColors.textMuted,
                    ),
                  ),
                ),
              if (widget.showHabits && habits.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final item in habits) _HabitSnapshotChip(item: item),
                  ],
                ),
                if (habitsWithNotes.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  for (final item in habitsWithNotes)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: _HabitNoteCallout(item: item),
                    ),
                ],
              ],
              if (widget.showIdeas && ideas.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'IDEAS CAPTURED THIS DAY',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 0.9,
                    fontWeight: FontWeight.w600,
                    color: KansoColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 86,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: ideas.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final idea = ideas[index];
                      return _MiniIdeaCard(
                        idea: idea,
                        onTap: () => _showIdeaPreview(context, idea),
                      );
                    },
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showIdeaPreview(BuildContext context, IdeaCard idea) async {
    final accent = parseHexColor(
      idea.colorHex,
      fallback: KansoColors.warmPeach,
    );
    await showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            backgroundColor: KansoColors.bgCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: accent.withValues(alpha: 0.5)),
            ),
            title: Text(idea.title),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (idea.content.isNotEmpty)
                    Text(
                      idea.content,
                      style: const TextStyle(
                        color: KansoColors.textPrimary,
                        height: 1.5,
                      ),
                    ),
                  if (idea.tags.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final t in idea.tags)
                          Chip(
                            label: Text('#$t'),
                            backgroundColor: accent.withValues(alpha: 0.16),
                            labelStyle: TextStyle(color: accent, fontSize: 12),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }
}

class _HabitSnapshotChip extends StatelessWidget {
  const _HabitSnapshotChip({required this.item});

  final HabitDaySnapshotItem item;

  @override
  Widget build(BuildContext context) {
    final accent = parseHexColor(item.habit.colorHex);
    final log = item.log;
    final done = item.isCompleted;
    final partial = !done && (log?.value ?? 0) > 0;

    final label = _formatLabel(item.habit, log);
    final bg =
        done
            ? accent.withValues(alpha: 0.22)
            : (partial ? accent.withValues(alpha: 0.10) : KansoColors.bgSubtle);
    final border =
        done
            ? accent
            : (partial
                ? accent.withValues(alpha: 0.45)
                : KansoColors.borderHairline);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            done
                ? Icons.check_circle_rounded
                : (partial
                    ? Icons.timelapse_rounded
                    : Icons.radio_button_unchecked_rounded),
            size: 14,
            color: (done || partial) ? accent : KansoColors.textMuted,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: done ? FontWeight.w600 : FontWeight.w400,
              color:
                  (done || partial)
                      ? KansoColors.textPrimary
                      : KansoColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  String _formatLabel(Habit habit, HabitLog? log) {
    if (habit.parameterType == HabitParameterType.boolean) {
      return habit.name;
    }
    final val = log?.value ?? 0.0;
    if (val <= 0) return habit.name;
    final valStr =
        val == val.roundToDouble()
            ? val.toInt().toString()
            : val.toStringAsFixed(1);
    final unit = habit.unit.isEmpty ? '' : ' ${habit.unit}';
    return '${habit.name} · $valStr$unit';
  }
}

class _HabitNoteCallout extends StatelessWidget {
  const _HabitNoteCallout({required this.item});

  final HabitDaySnapshotItem item;

  @override
  Widget build(BuildContext context) {
    final accent = parseHexColor(item.habit.colorHex);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: KansoColors.bgSubtle,
        borderRadius: BorderRadius.circular(10),
        border: Border(left: BorderSide(color: accent, width: 3)),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            fontSize: 12,
            color: KansoColors.textPrimary,
            height: 1.4,
          ),
          children: [
            TextSpan(
              text: '${item.habit.name}: ',
              style: TextStyle(fontWeight: FontWeight.w600, color: accent),
            ),
            TextSpan(text: item.log!.note!),
          ],
        ),
      ),
    );
  }
}

class _MiniIdeaCard extends StatelessWidget {
  const _MiniIdeaCard({required this.idea, required this.onTap});

  final IdeaCard idea;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = parseHexColor(
      idea.colorHex,
      fallback: KansoColors.warmPeach,
    );
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        width: 170,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: KansoColors.bgSubtle,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: accent.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              idea.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: accent,
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Text(
                idea.content.isEmpty ? 'Tap to view idea' : idea.content,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: KansoColors.textSecondary,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
