import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/kanso_routes.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_dyes.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../domain/seed_of_the_day.dart';
import '../controllers/seed_of_the_day_controller.dart';

/// "Seed of the day": one older idea, brought back so it isn't forgotten.
/// Hidden when there is no idea older than today.
class SeedOfTheDayStrip extends ConsumerWidget {
  const SeedOfTheDayStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seed = ref.watch(seedOfTheDayProvider).valueOrNull;
    if (seed == null) return const SizedBox.shrink();

    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    final green = palette.resolveAccent(KansoDyes.teaGreen);
    final age = ideaAgeInDays(seed, DateTime.now());

    return Padding(
      padding: const EdgeInsets.only(top: KansoSpace.md),
      child: Material(
        color: palette.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: KansoRadius.mdAll,
          side: BorderSide(color: palette.borderHairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(KansoRoutes.thinkingFor(seed.id)),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 44,
                  color: green,
                  child: Icon(
                    Icons.spa_outlined,
                    color: palette.inkOnAccent(green),
                    size: KansoIconSize.md,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: KansoSpace.sm,
                      vertical: KansoSpace.xs,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'SEED OF THE DAY · ${age == 1 ? '1 DAY' : '$age DAYS'} OLD',
                          style: textTheme.labelSmall,
                        ),
                        Text(
                          seed.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: KansoSpace.sm),
                  child: Row(
                    children: [
                      Text(
                        'Think',
                        style: textTheme.labelLarge?.copyWith(
                          color: palette.seal,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: KansoIconSize.sm,
                        color: palette.seal,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
