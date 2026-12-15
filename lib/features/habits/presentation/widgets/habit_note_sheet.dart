import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/utils/date_key.dart';
import '../../domain/habit.dart';
import 'habit_icons.dart';

Future<String?> showHabitNoteSheet(
  BuildContext context, {
  required Habit habit,
  required String dateKey,
  String? initialNote,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder:
        (context) => _HabitNoteSheet(
          habit: habit,
          dateKey: dateKey,
          initialNote: initialNote ?? '',
        ),
  );
}

class _HabitNoteSheet extends StatefulWidget {
  const _HabitNoteSheet({
    required this.habit,
    required this.dateKey,
    required this.initialNote,
  });

  final Habit habit;
  final String dateKey;
  final String initialNote;

  @override
  State<_HabitNoteSheet> createState() => _HabitNoteSheetState();
}

class _HabitNoteSheetState extends State<_HabitNoteSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNote);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final formattedDate = DateFormat(
      'EEE, MMM d, yyyy',
    ).format(DateKey.parse(widget.dateKey));
    final accent = palette.resolveAccent(parseHexColor(widget.habit.colorHex));

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 20),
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
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(habitIconFor(widget.habit.iconName), color: accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.habit.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        formattedDate,
                        style: TextStyle(
                          fontSize: 12,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              maxLines: 4,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Add a quick note for this day...',
                filled: true,
                fillColor: palette.bgSubtle,
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(14)),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: palette.inkOnAccent(accent),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(_controller.text),
                child: const Text(
                  'Save Day Note',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
