import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/utils/date_key.dart';
import '../../domain/habit.dart';
import '../habit_icons.dart';

/// HabitKit-inspired segmented circular `+` progress button for numeric habits,
/// and crisp squircle `✓` button for Yes/No habits.
class HabitQuickActionButton extends StatelessWidget {
  const HabitQuickActionButton({
    super.key,
    required this.habit,
    required this.currentValue,
    required this.isCompleted,
    required this.onTap,
    this.onLongPress,
  });

  final Habit habit;
  final double currentValue;
  final bool isCompleted;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final rawAccent = parseHexColor(habit.colorHex);
    final accent = palette.resolveAccent(rawAccent);

    if (habit.parameterType == HabitParameterType.boolean) {
      return Tooltip(
        message: isCompleted ? 'Mark incomplete' : 'Mark complete',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isCompleted ? accent : palette.bgCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isCompleted ? accent : palette.borderHairline,
                  width: 1.2,
                ),
              ),
              child: Icon(
                Icons.check_rounded,
                size: 21,
                color:
                    isCompleted
                        ? palette.inkOnAccent(accent)
                        : palette.textSecondary,
              ),
            ),
          ),
        ),
      );
    }

    final progress =
        habit.targetValue <= 0
            ? (isCompleted ? 1.0 : 0.0)
            : (currentValue / habit.targetValue).clamp(0.0, 1.0);

    return Tooltip(
      message: 'Tap to log value · Hold to toggle complete',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          onLongPress: onLongPress,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: palette.bgCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.borderHairline, width: 1),
            ),
            child: CustomPaint(
              painter: _SegmentedRingPainter(
                progress: progress,
                activeColor: accent,
                trackColor:
                    palette.isMonochrome
                        ? palette.borderHairline
                        : accent.withValues(alpha: 0.22),
              ),
              child: Center(
                child: Icon(
                  isCompleted ? Icons.check_rounded : Icons.add_rounded,
                  size: 19,
                  color: isCompleted ? accent : palette.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentedRingPainter extends CustomPainter {
  _SegmentedRingPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  final double progress;
  final Color activeColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 5.5;
    final rect = Rect.fromCircle(center: center, radius: radius);

    const segments = 8;
    const gapRadians = 0.20;
    final segmentSweep = (2 * math.pi / segments) - gapRadians;
    final activeSegments = (progress * segments).round();

    final trackPaint =
        Paint()
          ..color = trackColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round;

    final activePaint =
        Paint()
          ..color = activeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8
          ..strokeCap = StrokeCap.round;

    for (var i = 0; i < segments; i++) {
      final startAngle = -math.pi / 2 + i * (segmentSweep + gapRadians);
      canvas.drawArc(
        rect,
        startAngle,
        segmentSweep,
        false,
        i < activeSegments ? activePaint : trackPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SegmentedRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}

/// HabitKit-inspired rich numeric logging bottom sheet:
/// Large `-` / centered numeric readout / `+`, progress bar (`Goal X · Y%`),
/// quick increment pills (`+1`, `+5`, `Goal`, `Reset 0`), note shortcut, and
/// full-width primary `Save` button.
Future<double?> showHabitLogSheet(
  BuildContext context, {
  required Habit habit,
  required String dateKey,
  required double currentValue,
  VoidCallback? onOpenNote,
}) {
  return showModalBottomSheet<double>(
    context: context,
    isScrollControlled: true,
    builder:
        (context) => _HabitLogBottomSheet(
          habit: habit,
          dateKey: dateKey,
          initialValue: currentValue,
          onOpenNote: onOpenNote,
        ),
  );
}

class _HabitLogBottomSheet extends StatefulWidget {
  const _HabitLogBottomSheet({
    required this.habit,
    required this.dateKey,
    required this.initialValue,
    this.onOpenNote,
  });

  final Habit habit;
  final String dateKey;
  final double initialValue;
  final VoidCallback? onOpenNote;

  @override
  State<_HabitLogBottomSheet> createState() => _HabitLogBottomSheetState();
}

class _HabitLogBottomSheetState extends State<_HabitLogBottomSheet> {
  late double _value;
  Timer? _repeatTimer;
  int _ticks = 0;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
  }

  @override
  void dispose() {
    _repeatTimer?.cancel();
    super.dispose();
  }

  double get _baseStep =>
      widget.habit.parameterType == HabitParameterType.duration ? 5.0 : 1.0;

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  void _adjust(double delta) {
    setState(() {
      _value = (_value + delta).clamp(0.0, 999999.0);
    });
  }

  void _startHold(int direction) {
    _repeatTimer?.cancel();
    _ticks = 0;
    _scheduleTick(direction);
  }

  void _scheduleTick(int direction) {
    final delayMs = _ticks < 4 ? 150 : (_ticks < 10 ? 85 : 50);
    final mult = _ticks < 10 ? 1.0 : 2.0;
    _repeatTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!mounted) return;
      _ticks++;
      _adjust(direction * _baseStep * mult);
      if (direction < 0 && _value <= 0) {
        _stopHold();
        return;
      }
      _scheduleTick(direction);
    });
  }

  void _stopHold() {
    _repeatTimer?.cancel();
    _repeatTimer = null;
  }

  Future<void> _editExactNumber() async {
    final palette = context.kanso;
    final accent = palette.resolveAccent(parseHexColor(widget.habit.colorHex));
    final parsed = await showCustomValueDialog(
      context,
      habit: widget.habit,
      currentValue: _value,
      accent: accent,
    );
    if (parsed != null && mounted) {
      setState(() => _value = parsed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final rawAccent = parseHexColor(widget.habit.colorHex);
    final accent = palette.resolveAccent(rawAccent);
    final parsedDate = DateKey.parse(widget.dateKey);
    final isToday = widget.dateKey == DateKey.today();
    final dateSubtitle =
        '${isToday ? 'Today · ' : ''}${DateFormat('EEE, d MMM').format(parsedDate)}';

    final target =
        widget.habit.targetValue <= 0 ? 1.0 : widget.habit.targetValue;
    final ratio = (_value / target).clamp(0.0, 1.0);
    final pct = (ratio * 100).round();
    final unitSuffix = widget.habit.unit.isEmpty ? '' : ' ${widget.habit.unit}';

    final quickStepA = _baseStep;
    final quickStepB = _baseStep * 5;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: palette.borderHairline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: palette.iconTileFill(rawAccent),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    habitIconFor(widget.habit.iconName),
                    color: accent,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.habit.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        dateSubtitle,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  style: IconButton.styleFrom(
                    backgroundColor: palette.bgSubtle,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: palette.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _BigStepTile(
                  icon: Icons.remove_rounded,
                  background: palette.bgSubtle,
                  foreground:
                      _value > 0 ? palette.textPrimary : palette.textMuted,
                  enabled: _value > 0,
                  onTap: () => _adjust(-_baseStep),
                  onHoldStart: () => _startHold(-1),
                  onHoldEnd: _stopHold,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: _editExactNumber,
                    child: Container(
                      height: 58,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: palette.bgSubtle,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: palette.borderHairline),
                      ),
                      child: Text(
                        _fmt(_value),
                        style: Theme.of(
                          context,
                        ).textTheme.headlineMedium?.copyWith(fontSize: 26),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                _BigStepTile(
                  icon: Icons.add_rounded,
                  background: palette.iconTileFill(rawAccent),
                  foreground: accent,
                  enabled: true,
                  onTap: () => _adjust(_baseStep),
                  onHoldStart: () => _startHold(1),
                  onHoldEnd: _stopHold,
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 5,
                backgroundColor: palette.bgSubtle,
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.track_changes_rounded, size: 14, color: accent),
                const SizedBox(width: 5),
                Text(
                  'Goal ${_fmt(target)}$unitSuffix',
                  style: TextStyle(fontSize: 12, color: palette.textSecondary),
                ),
                const Spacer(),
                Text(
                  '$pct%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _QuickChip(
                    label: '+${_fmt(quickStepA)}',
                    onTap: () => _adjust(quickStepA),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _QuickChip(
                    label: '+${_fmt(quickStepB)}',
                    onTap: () => _adjust(quickStepB),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _QuickChip(
                    label: _fmt(target),
                    icon: Icons.flag_outlined,
                    highlighted: true,
                    accent: accent,
                    rawAccent: rawAccent,
                    onTap: () => setState(() => _value = target),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _QuickChip(
                    label: '0',
                    icon: Icons.refresh_rounded,
                    onTap: () => setState(() => _value = 0),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                if (widget.onOpenNote != null) ...[
                  SizedBox(
                    width: 50,
                    height: 50,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        shape: const CircleBorder(),
                        side: BorderSide(color: palette.borderHairline),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop(_value);
                        widget.onOpenNote!();
                      },
                      child: Icon(
                        Icons.edit_note_rounded,
                        size: 22,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.primary,
                        foregroundColor: palette.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop(_value),
                      child: Text(
                        'Save ${_fmt(_value)}$unitSuffix',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BigStepTile extends StatelessWidget {
  const _BigStepTile({
    required this.icon,
    required this.background,
    required this.foreground,
    required this.enabled,
    required this.onTap,
    required this.onHoldStart,
    required this.onHoldEnd,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final bool enabled;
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
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, size: 24, color: foreground),
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.label,
    required this.onTap,
    this.icon,
    this.highlighted = false,
    this.accent,
    this.rawAccent,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool highlighted;
  final Color? accent;
  final Color? rawAccent;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final bg =
        highlighted && rawAccent != null
            ? palette.iconTileFill(rawAccent!)
            : palette.bgSubtle;
    final fg = highlighted && accent != null ? accent! : palette.textPrimary;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color:
                highlighted && accent != null
                    ? accent!.withValues(alpha: 0.35)
                    : palette.borderHairline,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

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
