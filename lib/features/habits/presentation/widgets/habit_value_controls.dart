import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../domain/habit.dart';
import 'custom_value_dialog.dart';

/// Unified inline habit controls used on detail/selected-day cards.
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
    final palette = context.kanso;
    final accent = palette.resolveAccent(widget.accent);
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
            color: done ? accent : palette.bgSubtle,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: done ? accent : palette.borderHairline),
          ),
          child: Icon(
            Icons.check_rounded,
            size: 19,
            color: done ? palette.inkOnAccent(accent) : palette.textSecondary,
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
          backgroundColor: palette.bgSubtle,
          iconColor: val > 0 ? palette.textPrimary : palette.textMuted,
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
                color: palette.bgSubtle,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: palette.borderHairline),
              ),
              alignment: Alignment.center,
              child: Text(
                valueLabel,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: accent,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        _HoldStepButton(
          icon: Icons.add_rounded,
          enabled: true,
          backgroundColor:
              palette.isMonochrome
                  ? palette.bgSubtle
                  : accent.withValues(alpha: 0.18),
          iconColor: accent,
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
