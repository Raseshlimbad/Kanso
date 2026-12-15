import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../domain/stamp_book.dart';
import '../controllers/journal_controller.dart';
import '../controllers/stamp_book_controller.dart';
import '../widgets/journal_content.dart';
import '../widgets/stamp_book_day_card.dart';
import '../widgets/stamp_book_grid.dart';
import '../widgets/stamp_book_stats.dart';

/// One month of journal days as a stamp book: each written day shows its
/// weather, with a few month stats and the picked day's snippet.
class StampBookScreen extends ConsumerWidget {
  const StampBookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    final month = ref.watch(stampBookMonthProvider);
    final asyncBook = ref.watch(stampBookProvider);
    final selectedKey = ref.watch(stampBookSelectedDayProvider);
    final now = DateTime.now();
    final isThisMonth = month.year == now.year && month.month == now.month;

    void shift(int delta) {
      ref.read(stampBookSelectedDayProvider.notifier).state = null;
      ref.read(stampBookMonthProvider.notifier).state = DateTime(
        month.year,
        month.month + delta,
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Stamp book')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                KansoSpace.md,
                KansoSpace.xxs,
                KansoSpace.md,
                KansoSpace.xxl * 2.5,
              ),
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Previous month',
                      icon: const Icon(Icons.chevron_left_rounded),
                      onPressed: () => shift(-1),
                    ),
                    Expanded(
                      child: Text(
                        DateFormat('MMMM y').format(month),
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Next month',
                      icon: const Icon(Icons.chevron_right_rounded),
                      onPressed: isThisMonth ? null : () => shift(1),
                    ),
                  ],
                ),
                asyncBook.when(
                  loading:
                      () => const Padding(
                        padding: EdgeInsets.symmetric(vertical: KansoSpace.xxl),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                  error:
                      (error, _) => Padding(
                        padding: const EdgeInsets.all(KansoSpace.lg),
                        child: Text('Could not open the stamp book: $error'),
                      ),
                  data: (book) {
                    final selected = _dayFor(book, selectedKey);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          '${book.stamps} of ${book.daysSoFar} days '
                          '${isThisMonth ? 'so far' : 'stamped'}',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                        const SizedBox(height: KansoSpace.md),
                        StampBookGrid(
                          book: book,
                          selectedKey: selectedKey,
                          onTapDay: (day) {
                            ref
                                .read(stampBookSelectedDayProvider.notifier)
                                .state = day.dateKey;
                          },
                        ),
                        const SizedBox(height: KansoSpace.md),
                        if (selected != null) ...[
                          StampBookDayCard(
                            day: selected,
                            onOpen: () => _openDay(context, ref, selected),
                          ),
                          const SizedBox(height: KansoSpace.md),
                        ],
                        StampBookStats(
                          stamps: book.stamps,
                          weather: journalWeatherFor(book.mostCommonMood),
                          longestRun: book.longestRun,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  StampBookDay? _dayFor(StampBookMonth book, String? key) {
    if (key == null) return null;
    for (final day in book.days) {
      if (day.dateKey == key) return day;
    }
    return null;
  }

  void _openDay(BuildContext context, WidgetRef ref, StampBookDay day) {
    ref.read(selectedJournalDateProvider.notifier).state = day.dateKey;
    if (context.canPop()) {
      context.pop();
    }
  }
}
