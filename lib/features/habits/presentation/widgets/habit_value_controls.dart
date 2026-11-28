import 'dart:async';

import 'package:flutter/material.dart';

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
      backgroundColor: KansoColors.bgCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: KansoColors.borderHairline),
      ),
      title: Text(widget.habit.name),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Target: ${_fmt(target)}$unitSuffix',
            style: const TextStyle(
              fontSize: 12,
              color: KansoColors.textSecondary,
            ),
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
              fillColor: KansoColors.bgSubtle,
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
                    backgroundColor: KansoColors.bgSubtle,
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
            foregroundColor: KansoColors.bgCanvas,
          ),
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

/// Unified habit tracking controls shared by HabitsScreen and HabitDetailScreen:
/// - Single-tap register / unregister toggle for ALL habit types
/// - Accelerating long-press `-` and `+` buttons for numeric parameters
/// - Tappable value pill to enter any custom value via keyboard
class HabitValueControls extends StatefulWidget {
  const HabitValueControls({
    super.key,
    required this.habit,
    required this.currentValue,
    required this.isCompleted,
    required this.accent,
    required this.onToggleComplete,
    required this.onValueCommitted,
    this.compact = false,
  });

  final Habit habit;
  final double currentValue;
  final bool isCompleted;
  final Color accent;
  final Future<void> Function() onToggleComplete;
  final Future<void> Function(double value) onValueCommitted;
  final bool compact;

  @override
  State<HabitValueControls> createState() => _HabitValueControlsState();
}

class _HabitValueControlsState extends State<HabitValueControls> {
  double? _holdingValue;
  Timer? _repeatTimer;
  int _ticks = 0;

  @override
  void didUpdateWidget(covariant HabitValueControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_repeatTimer == null && oldWidget.currentValue != widget.currentValue) {
      _holdingValue = null;
    }
  }

  @override
  void dispose() {
    _repeatTimer?.cancel();
    super.dispose();
  }

  double get _displayValue => _holdingValue ?? widget.currentValue;

  double get _baseStep =>
      widget.habit.parameterType == HabitParameterType.duration ? 5.0 : 1.0;

  void _stepOnce(int direction) {
    final next = (_displayValue + direction * _baseStep).clamp(0.0, 999999.0);
    setState(() => _holdingValue = next);
    unawaited(widget.onValueCommitted(next));
  }

  void _startHold(int direction) {
    _repeatTimer?.cancel();
    _ticks = 0;
    _holdingValue = widget.currentValue;
    _scheduleTick(direction);
  }

  void _scheduleTick(int direction) {
    final delayMs = _ticks < 4 ? 170 : (_ticks < 10 ? 95 : 55);
    final multiplier = _ticks < 12 ? 1.0 : 2.0;

    _repeatTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!mounted) return;
      _ticks++;
      final next = ((_holdingValue ?? widget.currentValue) +
              direction * _baseStep * multiplier)
          .clamp(0.0, 999999.0);
      setState(() => _holdingValue = next);
      if (direction < 0 && next <= 0) {
        _stopHold();
        return;
      }
      _scheduleTick(direction);
    });
  }

  void _stopHold() {
    _repeatTimer?.cancel();
    _repeatTimer = null;
    final committed = _holdingValue;
    if (committed != null) {
      unawaited(widget.onValueCommitted(committed));
    }
  }

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  Future<void> _openKeyboardInput() async {
    final result = await showCustomValueDialog(
      context,
      habit: widget.habit,
      currentValue: _displayValue,
      accent: widget.accent,
    );
    if (result == null) return;
    setState(() => _holdingValue = result);
    await widget.onValueCommitted(result);
  }

  void _handleToggle() {
    _repeatTimer?.cancel();
    _repeatTimer = null;
    setState(() => _holdingValue = null);
    unawaited(widget.onToggleComplete());
  }

  @override
  Widget build(BuildContext context) {
    final done =
        _holdingValue != null
            ? (_holdingValue! >= widget.habit.targetValue && _holdingValue! > 0)
            : widget.isCompleted;

    final toggleButton = Tooltip(
      message: done ? 'Unregister habit' : 'Register as complete',
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: _handleToggle,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: done ? widget.accent : KansoColors.bgSubtle,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: done ? widget.accent : KansoColors.borderHairline,
            ),
          ),
          child: Icon(
            Icons.check_rounded,
            size: 19,
            color: done ? KansoColors.bgCanvas : KansoColors.textSecondary,
          ),
        ),
      ),
    );

    if (widget.habit.parameterType == HabitParameterType.boolean) {
      return toggleButton;
    }

    final val = _displayValue;
    final valueLabel =
        widget.compact
            ? _fmt(val)
            : '${_fmt(val)} / ${_fmt(widget.habit.targetValue)}';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _HoldStepButton(
          icon: Icons.remove_rounded,
          enabled: val > 0,
          backgroundColor: KansoColors.bgSubtle,
          iconColor: val > 0 ? KansoColors.textPrimary : KansoColors.textMuted,
          onTap: () => _stepOnce(-1),
          onHoldStart: () => _startHold(-1),
          onHoldEnd: _stopHold,
        ),
        const SizedBox(width: 6),
        Tooltip(
          message: 'Tap to enter exact value',
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: _openKeyboardInput,
            child: Container(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 36),
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: KansoColors.bgSubtle,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: KansoColors.borderHairline),
              ),
              alignment: Alignment.center,
              child: Text(
                valueLabel,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: widget.accent,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        _HoldStepButton(
          icon: Icons.add_rounded,
          enabled: true,
          backgroundColor: widget.accent.withValues(alpha: 0.2),
          iconColor: widget.accent,
          onTap: () => _stepOnce(1),
          onHoldStart: () => _startHold(1),
          onHoldEnd: _stopHold,
        ),
        const SizedBox(width: 8),
        toggleButton,
      ],
    );
  }
}

class _HoldStepButton extends StatelessWidget {
  const _HoldStepButton({
    required this.icon,
    required this.enabled,
    required this.backgroundColor,
    required this.iconColor,
    required this.onTap,
    required this.onHoldStart,
    required this.onHoldEnd,
  });

  final IconData icon;
  final bool enabled;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback onTap;
  final VoidCallback onHoldStart;
  final VoidCallback onHoldEnd;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      onLongPressStart: enabled ? (_) => onHoldStart() : null,
      onLongPressEnd: enabled ? (_) => onHoldEnd() : null,
      onLongPressCancel: enabled ? onHoldEnd : null,
      child: Container(
        width: 34,
        height: 36,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: iconColor),
      ),
    );
  }
}
