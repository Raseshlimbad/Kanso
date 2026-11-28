import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/app/app.dart';
import 'package:kanso/core/database/kanso_database.dart';
import 'package:kanso/core/providers/kanso_providers.dart';
import 'package:kanso/features/habits/domain/habit.dart';
import 'package:kanso/features/habits/presentation/habits_controller.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  testWidgets(
    'KansoApp renders 4-tab navigation shell and Habits empty state',
    (tester) async {
      final db = await KansoDatabase.openInMemory(factory: databaseFactoryFfi);
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [kansoDatabaseProvider.overrideWithValue(db)],
          child: const KansoApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Habits'), findsWidgets);
      expect(find.text('Ideas'), findsOneWidget);
      expect(find.text('Journal'), findsOneWidget);
      expect(find.text('Analytics'), findsOneWidget);
      expect(find.text('Start your daily rhythm'), findsOneWidget);
    },
  );

  test(
    'computeHabitStreaks calculates current, best, and 30d rate accurately',
    () {
      final now = DateTime(2026, 11, 28);
      HabitLog makeLog(String date, {bool completed = true}) {
        return HabitLog(
          id: date,
          habitId: 'h1',
          logDate: date,
          value: completed ? 1 : 0,
          completed: completed,
          updatedAt: now,
        );
      }

      final logs = <String, HabitLog>{
        '2026-11-20': makeLog('2026-11-20'),
        '2026-11-21': makeLog('2026-11-21'),
        '2026-11-22': makeLog('2026-11-22'),
        '2026-11-23': makeLog('2026-11-23'),
        '2026-11-27': makeLog('2026-11-27'),
        '2026-11-28': makeLog('2026-11-28'),
      };

      final summary = computeHabitStreaks(logs, referenceDate: now);
      expect(summary.currentStreak, 2);
      expect(summary.bestStreak, 4);
      expect(summary.totalCompletions, 6);
      expect(summary.completionRate30d, closeTo(6 / 30, 0.001));
    },
  );
}
