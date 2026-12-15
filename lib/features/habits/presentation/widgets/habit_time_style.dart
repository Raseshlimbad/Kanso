import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_dyes.dart';
import '../../domain/habit.dart';

/// Icon and dye for each part of the day.
extension HabitTimeOfDayStyle on HabitTimeOfDay {
  IconData get icon => switch (this) {
    HabitTimeOfDay.morning => Icons.wb_twilight_rounded,
    HabitTimeOfDay.day => Icons.wb_sunny_outlined,
    HabitTimeOfDay.night => Icons.nightlight_outlined,
    HabitTimeOfDay.anytime => Icons.all_inclusive_rounded,
  };

  Color get dye => switch (this) {
    HabitTimeOfDay.morning => KansoDyes.persimmon,
    HabitTimeOfDay.day => KansoDyes.gold,
    HabitTimeOfDay.night => KansoDyes.nightBlue,
    HabitTimeOfDay.anytime => KansoDyes.celadon,
  };
}
