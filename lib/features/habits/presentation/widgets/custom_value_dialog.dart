import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../domain/habit.dart';

/// Opens a keyboard-first dialog to enter any exact numeric parameter value.
Future<double?> showCustomValueDialog(
  BuildContext context, {
  required Habit habit,
  required double currentValue,
  required Color accent,
}) {
  return showDialog<double>(
    context: context,
    builder:
        (context) => _CustomValueDialog(
          habit: habit,
          currentValue: currentValue,
          accent: accent,
        ),
  );
}

class _CustomValueDialog extends StatefulWidget {
  const _CustomValueDialog({
    required this.habit,
    required this.currentValue,
    required this.accent,
  });

  final Habit habit;
  final double currentValue;
  final Color accent;

  @override
  State<_CustomValueDialog> createState() => _CustomValueDialogState();
}

class _CustomValueDialogState extends State<_CustomValueDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.currentValue > 0 ? _fmt(widget.currentValue) : '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  void _setQuickValue(double value) {
    _controller.text = _fmt(value);
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: _controller.text.length),
    );
  }

  void _submit() {
    final raw = _controller.text.trim();
    if (raw.isEmpty) {
      Navigator.of(context).pop(0.0);
      return;
    }
    final parsed = double.tryParse(raw);
    if (parsed == null || parsed < 0) return;
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final unitSuffix = widget.habit.unit.isEmpty ? '' : ' ${widget.habit.unit}';
    final target = widget.habit.targetValue;
    final quickPresets =
        <double>{
            if (target >= 4) (target * 0.25).roundToDouble(),
            if (target >= 2) (target * 0.5).roundToDouble(),
            if (target >= 4) (target * 0.75).roundToDouble(),
            target,
          }.where((v) => v > 0).toList()
          ..sort();

    return AlertDialog(
      title: Text(widget.habit.name),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Target: ${_fmt(target)}$unitSuffix',
            style: TextStyle(fontSize: 12, color: palette.textSecondary),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'Enter value',
              suffixText: widget.habit.unit.isEmpty ? null : widget.habit.unit,
              filled: true,
              fillColor: palette.bgSubtle,
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          if (quickPresets.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final val in quickPresets)
                  ActionChip(
                    label: Text('${_fmt(val)}$unitSuffix'),
                    backgroundColor: palette.bgSubtle,
                    onPressed: () => _setQuickValue(val),
                  ),
              ],
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(0.0),
          child: const Text('Clear (0)'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: widget.accent,
            foregroundColor: palette.inkOnAccent(widget.accent),
          ),
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
