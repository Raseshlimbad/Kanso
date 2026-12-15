import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/feel/kanso_feel.dart';
import '../../../../core/router/kanso_routes.dart';
import '../../../../core/theme/kanso_appearance.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../../../core/ui/kanso_ui.dart';
import '../../domain/habit.dart';
import '../controllers/habits_controller.dart';
import 'habit_icons.dart';
import 'habit_log_sheet.dart';
import 'habit_note_sheet.dart';

/// One habit on Today: tap the square to stamp it done, tap the card to
/// open it, hold to log a number or a note, swipe left for a rest day.
class InkHabitCard extends ConsumerWidget {
  const InkHabitCard({
    super.key,
    required this.habit,
    required this.dateKey,
    required this.logsByDate,
  });

  final Habit habit;
  final String dateKey;
  final Map<String, HabitLog> logsByDate;

  bool get _isNumeric => habit.parameterType != HabitParameterType.boolean;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    final log = logsByDate[dateKey];
    final done = log?.completed ?? false;
    final rest = (log?.isRest ?? false) && !done;
    final raw = parseHexColor(habit.colorHex);
    final accent = palette.resolveAccent(raw);
    final value = log?.value ?? 0.0;
    final progress =
        done
            ? 1.0
            : habit.targetValue <= 0
            ? 0.0
            : (value / habit.targetValue).clamp(0.0, 1.0);
    final justStamped =
        done &&
        log != null &&
        DateTime.now().toUtc().difference(log.updatedAt.toUtc()).inSeconds < 3;

    final nameStyle =
        palette.isInk
            ? textTheme.titleMedium?.copyWith(
              fontFamily: KansoTypography.inkDisplayFamily,
              fontWeight: FontWeight.w600,
            )
            : textTheme.titleMedium;
    final monoStyle = textTheme.bodySmall?.copyWith(
      fontFamily: KansoTypography.inkMonoFamily,
      color: palette.textSecondary,
    );

    final card = Container(
      decoration: BoxDecoration(
        color:
            done
                ? Color.alphaBlend(
                  accent.withValues(alpha: 0.08),
                  palette.cardTint(raw),
                )
                : palette.cardTint(raw),
        borderRadius: KansoRadius.lgAll,
        border: Border.all(
          color:
              palette.isMonochrome
                  ? palette.borderHairline
                  : accent.withValues(alpha: 0.35),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push(KansoRoutes.habitDetail(habit.id)),
          onLongPress: () => unawaited(_openLogOrNote(context, ref, log)),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 4, color: accent),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      KansoSpace.md,
                      KansoSpace.sm,
                      KansoSpace.xs,
                      KansoSpace.sm,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: nameStyle,
                        ),
                        const SizedBox(height: KansoSpace.xs),
                        Row(
                          children: [
                            if (!rest) ...[
                              Flexible(
                                flex: 2,
                                child: ClipRRect(
                                  borderRadius: KansoRadius.pillAll,
                                  child: LinearProgressIndicator(
                                    value: progress,
                                    minHeight: 4,
                                    color: accent,
                                    backgroundColor: palette.bgSubtle,
                                  ),
                                ),
                              ),
                              const SizedBox(width: KansoSpace.xs),
                            ],
                            Flexible(
                              flex: 3,
                              child: Text(
                                _status(done: done, rest: rest, value: value),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: monoStyle,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (_isNumeric && !done && !rest)
                  Center(
                    child: _StepButton(
                      habit: habit,
                      onTap: () => unawaited(_step(context, ref, log)),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(KansoSpace.xs),
                  child: Center(
                    child: _StampSlot(
                      done: done,
                      rest: rest,
                      animate: justStamped,
                      label: habit.name,
                      onTap: () => unawaited(_toggle(context, ref, done)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Dismissible(
      key: ValueKey('rest-${habit.id}-$dateKey'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        await _toggleRest(context, ref);
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: KansoSpace.lg),
        decoration: BoxDecoration(
          color: palette.bgSubtle,
          borderRadius: KansoRadius.lgAll,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.pause_circle_outline_rounded,
              color: palette.textSecondary,
            ),
            const SizedBox(width: KansoSpace.xs),
            Text(
              rest ? 'Undo rest day' : 'Rest day',
              style: textTheme.titleSmall,
            ),
          ],
        ),
      ),
      child: Semantics(
        customSemanticsActions: {
          CustomSemanticsAction(
                label: rest ? 'Undo rest day' : 'Take a rest day',
              ):
              () => unawaited(_toggleRest(context, ref)),
        },
        child: card,
      ),
    );
  }

  String _status({
    required bool done,
    required bool rest,
    required double value,
  }) {
    if (rest) return 'rest day · streak kept';
    if (!_isNumeric) return done ? 'stamped' : 'not yet';
    final unit = habit.unit.isEmpty ? '' : ' ${habit.unit}';
    return '${_fmt(value)} / ${_fmt(habit.targetValue)}$unit';
  }

  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref,
    bool wasDone,
  ) async {
    final feel = ref.read(kansoFeelProvider.notifier);
    unawaited(feel.play(wasDone ? KansoSound.tap : KansoSound.stamp));
    final controller = ref.read(habitsControllerProvider.notifier);
    await controller.toggleHabitCompletion(habit, dateKey);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            wasDone ? 'Unstamped "${habit.name}"' : 'Stamped "${habit.name}"',
          ),
          action: SnackBarAction(
            label: 'Undo',
            onPressed:
                () =>
                    unawaited(controller.toggleHabitCompletion(habit, dateKey)),
          ),
        ),
      );
  }

  Future<void> _step(BuildContext context, WidgetRef ref, HabitLog? log) async {
    if (habit.parameterType == HabitParameterType.scale) {
      return _openLogOrNote(context, ref, log);
    }
    final next = (log?.value ?? 0) + habitStepFor(habit);
    final reaches = next >= habit.targetValue;
    unawaited(
      ref
          .read(kansoFeelProvider.notifier)
          .play(reaches ? KansoSound.stamp : KansoSound.tap),
    );
    await ref
        .read(habitsControllerProvider.notifier)
        .logHabitValue(habit: habit, dateKey: dateKey, value: next);
  }

  Future<void> _toggleRest(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(habitsControllerProvider.notifier);
    final wasRest = logsByDate[dateKey]?.isRest ?? false;
    final ok = await controller.toggleRestDay(habit, dateKey);
    unawaited(ref.read(kansoFeelProvider.notifier).play(KansoSound.paper));
    final logs =
        ref.read(habitsControllerProvider).valueOrNull?.logsByHabit[habit.id] ??
        const <String, HabitLog>{};
    final left = restDaysLeftInMonth(habit, logs, reference: DateTime.now());
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            !ok
                ? 'No rest days left this month for "${habit.name}"'
                : wasRest
                ? 'Rest day removed'
                : 'Rest day. Your streak is kept ($left left this month)',
          ),
        ),
      );
  }

  Future<void> _openLogOrNote(
    BuildContext context,
    WidgetRef ref,
    HabitLog? log,
  ) async {
    final controller = ref.read(habitsControllerProvider.notifier);
    unawaited(ref.read(kansoFeelProvider.notifier).play(KansoSound.paper));
    Future<void> openNote() async {
      final note = await showHabitNoteSheet(
        context,
        habit: habit,
        dateKey: dateKey,
        initialNote: log?.note,
      );
      if (note == null) return;
      await controller.saveHabitNote(
        habit: habit,
        dateKey: dateKey,
        note: note,
      );
    }

    if (!_isNumeric) return openNote();
    final result = await showHabitLogSheet(
      context,
      habit: habit,
      dateKey: dateKey,
      currentValue: log?.value ?? 0.0,
      onOpenNote: openNote,
    );
    if (result == null) return;
    if (result >= habit.targetValue) {
      unawaited(ref.read(kansoFeelProvider.notifier).play(KansoSound.stamp));
    }
    await controller.logHabitValue(
      habit: habit,
      dateKey: dateKey,
      value: result,
    );
  }
}

/// How much one tap of the + button adds.
double habitStepFor(Habit habit) {
  if (habit.parameterType == HabitParameterType.duration) {
    final u = habit.unit.toLowerCase();
    if (u.startsWith('min')) return habit.targetValue >= 30 ? 10 : 5;
  }
  if (habit.targetValue >= 1000) {
    return (habit.targetValue / 10).roundToDouble();
  }
  return 1;
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.habit, required this.onTap});

  final Habit habit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final step = habitStepFor(habit);
    final label =
        habit.parameterType == HabitParameterType.scale
            ? 'Rate'
            : '+${step == step.roundToDouble() ? step.toInt() : step}';
    return Tooltip(
      message:
          habit.parameterType == HabitParameterType.scale
              ? 'Rate today'
              : 'Add $label',
      child: SizedBox.square(
        dimension: KansoIconSize.minTapTarget,
        child: Material(
          color: Colors.transparent,
          shape: CircleBorder(
            side: BorderSide(color: palette.textPrimary, width: 1.4),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Center(
              child: Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StampSlot extends StatelessWidget {
  const _StampSlot({
    required this.done,
    required this.rest,
    required this.animate,
    required this.label,
    required this.onTap,
  });

  final bool done;
  final bool rest;
  final bool animate;
  final String label;
  final VoidCallback onTap;

  static const double _size = 48;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final Widget face;
    if (done) {
      face = KansoSealStamp(color: palette.seal, size: _size, animate: animate);
    } else {
      face = Container(
        width: _size - 6,
        height: _size - 6,
        decoration: BoxDecoration(
          color: rest ? palette.bgSubtle : Colors.transparent,
          borderRadius: KansoRadius.mdAll,
          border: Border.all(
            color: palette.textSecondary.withValues(alpha: 0.6),
            width: 1.2,
          ),
        ),
        child: Icon(
          rest ? Icons.pause_rounded : Icons.check_rounded,
          size: KansoIconSize.md,
          color: palette.textSecondary.withValues(alpha: rest ? 0.9 : 0.35),
        ),
      );
    }
    return Tooltip(
      message: done ? 'Unstamp $label' : 'Stamp $label done',
      child: InkWell(
        borderRadius: KansoRadius.mdAll,
        onTap: onTap,
        child: SizedBox.square(dimension: _size, child: Center(child: face)),
      ),
    );
  }
}
