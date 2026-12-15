import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../habits/domain/habit.dart';
import '../../../habits/presentation/widgets/habit_icons.dart';
import '../../../ideas/domain/idea_card.dart';
import '../../domain/journal_entry.dart';

/// Auto-linked visual card surfaced at the top of each Daily Journal entry,
/// combining that day's completed/partial habits, habit notes, and idea cards.
class DaySnapshotCard extends StatelessWidget {
  const DaySnapshotCard({
    super.key,
    required this.snapshot,
    required this.showHabits,
    required this.showIdeas,
    required this.onToggleShowHabits,
    required this.onToggleShowIdeas,
    required this.onInsertSummaryIntoJournal,
    required this.expanded,
    required this.onToggleExpanded,
  });

  final DailyJournalSnapshot snapshot;
  final bool showHabits;
  final bool showIdeas;
  final VoidCallback onToggleShowHabits;
  final VoidCallback onToggleShowIdeas;
  final VoidCallback onInsertSummaryIntoJournal;

  /// Whether the card shows its chips and lists, or only the header.
  final bool expanded;
  final VoidCallback onToggleExpanded;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final accent = palette.resolveAccent(KansoColors.softLavender);
    final habits = snapshot.habits;
    final ideas = snapshot.ideas;
    final completedCount = snapshot.completedHabitCount;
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
              onTap: onToggleExpanded,
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: palette.iconTileFill(KansoColors.softLavender),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      size: 16,
                      color: accent,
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
                          '$completedCount/${habits.length} habits · ${ideas.length} ${ideas.length == 1 ? 'idea' : 'ideas'}',
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (hasAnyData)
                    IconButton(
                      tooltip: 'Insert day summary into reflection',
                      icon: Icon(
                        Icons.playlist_add_rounded,
                        size: 20,
                        color: accent,
                      ),
                      onPressed: onInsertSummaryIntoJournal,
                    ),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: palette.textSecondary,
                  ),
                ],
              ),
            ),
            if (expanded) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    label: const Text('Habits'),
                    selected: showHabits,
                    onSelected: (_) => onToggleShowHabits(),
                  ),
                  FilterChip(
                    label: const Text('Ideas'),
                    selected: showIdeas,
                    onSelected: (_) => onToggleShowIdeas(),
                  ),
                ],
              ),
              if (!hasAnyData)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    'Log habits or capture ideas for this day and they will appear here automatically.',
                    style: TextStyle(fontSize: 12, color: palette.textMuted),
                  ),
                ),
              if (showHabits && habits.isNotEmpty) ...[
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
              if (showIdeas && ideas.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'IDEAS CAPTURED THIS DAY',
                  style: Theme.of(context).textTheme.labelSmall,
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
    final palette = context.kanso;
    final rawAccent = parseHexColor(
      idea.colorHex,
      fallback: KansoColors.warmPeach,
    );
    final accent = palette.resolveAccent(rawAccent);
    await showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(idea.title),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (idea.content.isNotEmpty)
                    Text(
                      idea.content,
                      style: TextStyle(color: palette.textPrimary, height: 1.5),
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
                            backgroundColor: palette.iconTileFill(rawAccent),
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
    final palette = context.kanso;
    final rawAccent = parseHexColor(item.habit.colorHex);
    final accent = palette.resolveAccent(rawAccent);
    final log = item.log;
    final done = item.isCompleted;
    final partial = !done && (log?.value ?? 0) > 0;

    final label = _formatLabel(item.habit, log);
    final bg =
        done
            ? palette.iconTileFill(rawAccent)
            : (partial
                ? palette.bgSubtle
                : palette.bgSubtle.withValues(alpha: 0.7));
    final border = done ? accent : palette.borderHairline;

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
            color: (done || partial) ? accent : palette.textMuted,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: done ? FontWeight.w600 : FontWeight.w400,
                color:
                    (done || partial)
                        ? palette.textPrimary
                        : palette.textSecondary,
              ),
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
    final palette = context.kanso;
    final accent = palette.resolveAccent(parseHexColor(item.habit.colorHex));
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: palette.bgSubtle,
        borderRadius: BorderRadius.circular(10),
        border: Border(left: BorderSide(color: accent, width: 3)),
      ),
      child: RichText(
        text: TextSpan(
          style: TextStyle(
            fontSize: 12,
            color: palette.textPrimary,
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
    final palette = context.kanso;
    final rawAccent = parseHexColor(
      idea.colorHex,
      fallback: KansoColors.warmPeach,
    );
    final accent = palette.resolveAccent(rawAccent);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        width: 170,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: palette.bgSubtle,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                palette.isMonochrome
                    ? palette.borderHairline
                    : accent.withValues(alpha: 0.4),
          ),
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
                style: TextStyle(
                  fontSize: 11,
                  color: palette.textSecondary,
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
