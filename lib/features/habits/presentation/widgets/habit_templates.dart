import '../../domain/habit.dart';

/// A ready-made habit to start from in the builder.
class HabitTemplate {
  const HabitTemplate({
    required this.name,
    required this.why,
    required this.type,
    required this.target,
    required this.unit,
    required this.iconName,
    required this.colorHex,
    required this.timeOfDay,
    required this.category,
  });

  final String name;
  final String why;
  final HabitParameterType type;
  final double target;
  final String unit;
  final String iconName;
  final String colorHex;
  final HabitTimeOfDay timeOfDay;
  final String category;
}

/// The habits most people start with; each one can be tuned after.
const List<HabitTemplate> habitTemplates = [
  HabitTemplate(
    name: 'Drink water',
    why: 'A clear head all afternoon',
    type: HabitParameterType.count,
    target: 8,
    unit: 'glasses',
    iconName: 'water_drop',
    colorHex: '#2E5AA7',
    timeOfDay: HabitTimeOfDay.anytime,
    category: 'Health',
  ),
  HabitTemplate(
    name: 'Read',
    why: 'Fall asleep with a story, not a screen',
    type: HabitParameterType.duration,
    target: 30,
    unit: 'min',
    iconName: 'menu_book',
    colorHex: '#8A4FA0',
    timeOfDay: HabitTimeOfDay.night,
    category: 'Growth',
  ),
  HabitTemplate(
    name: 'Walk',
    why: 'Fresh air and a slower mind',
    type: HabitParameterType.count,
    target: 6000,
    unit: 'steps',
    iconName: 'directions_run',
    colorHex: '#5E8F32',
    timeOfDay: HabitTimeOfDay.day,
    category: 'Health',
  ),
  HabitTemplate(
    name: 'Sit quietly',
    why: 'Ten calm minutes before the day starts',
    type: HabitParameterType.duration,
    target: 10,
    unit: 'min',
    iconName: 'self_improvement',
    colorHex: '#3E9C8F',
    timeOfDay: HabitTimeOfDay.morning,
    category: 'Mind',
  ),
  HabitTemplate(
    name: 'Stretch',
    why: 'Loose shoulders, better sleep',
    type: HabitParameterType.boolean,
    target: 1,
    unit: '',
    iconName: 'fitness_center',
    colorHex: '#E0702A',
    timeOfDay: HabitTimeOfDay.morning,
    category: 'Health',
  ),
  HabitTemplate(
    name: 'Morning pages',
    why: 'Empty the head onto paper',
    type: HabitParameterType.boolean,
    target: 1,
    unit: '',
    iconName: 'edit_note',
    colorHex: '#D99A1E',
    timeOfDay: HabitTimeOfDay.morning,
    category: 'Mind',
  ),
  HabitTemplate(
    name: 'No sugar',
    why: 'Steady energy, no afternoon crash',
    type: HabitParameterType.boolean,
    target: 1,
    unit: '',
    iconName: 'restaurant',
    colorHex: '#D4688A',
    timeOfDay: HabitTimeOfDay.anytime,
    category: 'Health',
  ),
  HabitTemplate(
    name: 'Deep work',
    why: 'One focused block on what matters',
    type: HabitParameterType.duration,
    target: 60,
    unit: 'min',
    iconName: 'code',
    colorHex: '#3B4A8C',
    timeOfDay: HabitTimeOfDay.day,
    category: 'Focus',
  ),
  HabitTemplate(
    name: 'Sleep by 11',
    why: 'Tomorrow starts tonight',
    type: HabitParameterType.boolean,
    target: 1,
    unit: '',
    iconName: 'bedtime',
    colorHex: '#3B4A8C',
    timeOfDay: HabitTimeOfDay.night,
    category: 'Health',
  ),
  HabitTemplate(
    name: 'Practice music',
    why: 'A little every day beats a lot on Sunday',
    type: HabitParameterType.duration,
    target: 20,
    unit: 'min',
    iconName: 'music_note',
    colorHex: '#C23B22',
    timeOfDay: HabitTimeOfDay.night,
    category: 'Growth',
  ),
];
