import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../core/feel/kanso_feel.dart';
import '../../../../core/ui/kanso_ui.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/utils/date_key.dart';
import '../../domain/habit.dart';
import 'habit_icons.dart';
import 'custom_value_dialog.dart';

/// Tactile rich numeric logging bottom sheet:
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

class _HabitLogBottomSheet extends ConsumerStatefulWidget {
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
  ConsumerState<_HabitLogBottomSheet> createState() =>
      _HabitLogBottomSheetState();
}

class _HabitLogBottomSheetState extends ConsumerState<_HabitLogBottomSheet> {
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

  /// One + / − tap: a wood-block tick, then the change.
  void _tap(double delta) {
    unawaited(ref.read(kansoFeelProvider.notifier).play(KansoSound.tap));
    _adjust(delta);
  }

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
                  onTap: () => _tap(-_baseStep),
                  onHoldStart: () => _startHold(-1),
                  onHoldEnd: _stopHold,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Center(
                    child: Tooltip(
                      message: 'Type an exact number',
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: _editExactNumber,
                        child: KansoBrushCircle(
                          progress: ratio,
                          color: accent,
                          trackColor: palette.borderHairline,
                          size: 132,
                          strokeWidth: 10,
                          semanticsLabel:
                              '${_fmt(_value)} of ${_fmt(widget.habit.targetValue)}',
                          child: Padding(
                            padding: const EdgeInsets.all(22),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _fmt(_value),
                                    style:
                                        Theme.of(
                                          context,
                                        ).textTheme.displaySmall,
                                  ),
                                  Text(
                                    'of ${_fmt(widget.habit.targetValue)}'
                                    '${widget.habit.unit.isEmpty ? '' : ' ${widget.habit.unit}'}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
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
                  onTap: () => _tap(_baseStep),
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
                    onTap: () => _tap(quickStepA),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _QuickChip(
                    label: '+${_fmt(quickStepB)}',
                    onTap: () => _tap(quickStepB),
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
