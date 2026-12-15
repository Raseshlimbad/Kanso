import 'package:material_ui/material_ui.dart';

import '../../../../core/reminders/reminder_prompts.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_dyes.dart';
import '../../domain/habit.dart';
import 'habit_icons.dart';
import 'habit_reminder_row.dart';
import 'habit_templates.dart';
import 'habit_time_style.dart';

class HabitFormResult {
  const HabitFormResult({
    required this.name,
    required this.description,
    required this.iconName,
    required this.colorHex,
    required this.parameterType,
    required this.targetValue,
    required this.unit,
    required this.category,
    this.timeOfDay = HabitTimeOfDay.anytime,
    this.restDaysPerMonth = defaultRestDaysPerMonth,
    this.reminderMinute,
  });

  final String name;
  final String description;
  final String iconName;
  final String colorHex;
  final HabitParameterType parameterType;
  final double targetValue;
  final String unit;
  final String category;
  final HabitTimeOfDay timeOfDay;
  final int restDaysPerMonth;

  /// Minutes after midnight, or null for no reminder.
  final int? reminderMinute;
}

class _ParameterPreset {
  const _ParameterPreset({
    required this.label,
    required this.target,
    required this.unit,
  });

  final String label;
  final double target;
  final String unit;
}

const Map<HabitParameterType, List<_ParameterPreset>> _presetsByType = {
  HabitParameterType.count: [
    _ParameterPreset(label: '8 glasses', target: 8, unit: 'glasses'),
    _ParameterPreset(label: '10 pages', target: 10, unit: 'pages'),
    _ParameterPreset(label: '20 reps', target: 20, unit: 'reps'),
    _ParameterPreset(label: '3 sessions', target: 3, unit: 'sessions'),
    _ParameterPreset(label: '10000 steps', target: 10000, unit: 'steps'),
  ],
  HabitParameterType.duration: [
    _ParameterPreset(label: '15 min', target: 15, unit: 'min'),
    _ParameterPreset(label: '30 min', target: 30, unit: 'min'),
    _ParameterPreset(label: '45 min', target: 45, unit: 'min'),
    _ParameterPreset(label: '60 min', target: 60, unit: 'min'),
    _ParameterPreset(label: '2 hrs', target: 2, unit: 'hrs'),
  ],
  HabitParameterType.scale: [
    _ParameterPreset(label: '3 / 5', target: 3, unit: '/ 5'),
    _ParameterPreset(label: '4 / 5', target: 4, unit: '/ 5'),
    _ParameterPreset(label: '5 / 5', target: 5, unit: '/ 5'),
    _ParameterPreset(label: '8 / 10', target: 8, unit: '/ 10'),
  ],
};

Future<HabitFormResult?> showHabitFormSheet(
  BuildContext context, {
  Habit? initialHabit,
  String? draftName,
  String? draftWhy,
}) {
  return showModalBottomSheet<HabitFormResult>(
    context: context,
    isScrollControlled: true,
    builder:
        (context) => _HabitFormSheet(
          initialHabit: initialHabit,
          draftName: draftName,
          draftWhy: draftWhy,
        ),
  );
}

class _HabitFormSheet extends StatefulWidget {
  const _HabitFormSheet({this.initialHabit, this.draftName, this.draftWhy});

  final Habit? initialHabit;

  /// Starting name and "why" for a new habit (e.g. from an idea).
  final String? draftName;
  final String? draftWhy;

  @override
  State<_HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<_HabitFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _targetController;
  late final TextEditingController _unitController;

  late HabitParameterType _parameterType;
  late String _colorHex;
  late String _iconName;
  late String _category;
  late HabitTimeOfDay _timeOfDay;
  late int _restDays;
  int? _reminderMinute;

  @override
  void initState() {
    super.initState();
    final h = widget.initialHabit;
    _nameController = TextEditingController(
      text: h?.name ?? widget.draftName ?? '',
    );
    _descController = TextEditingController(
      text: h?.description ?? widget.draftWhy ?? '',
    );
    _parameterType = h?.parameterType ?? HabitParameterType.boolean;
    _targetController = TextEditingController(
      text: h != null ? _formatNumber(h.targetValue) : '1',
    );
    _unitController = TextEditingController(text: h?.unit ?? '');
    _colorHex = h?.colorHex ?? KansoDyes.named.first.$1;
    _iconName = h?.iconName ?? 'check_circle';
    _category = h?.category ?? habitCategoryPresets.first;
    _timeOfDay = h?.timeOfDay ?? HabitTimeOfDay.anytime;
    _restDays = h?.restDaysPerMonth ?? defaultRestDaysPerMonth;
    _reminderMinute = h?.reminderMinute;
  }

  Future<void> _pickReminder() async {
    final picked = await pickReminderMinute(
      context,
      initialMinute: _reminderMinute ?? _suggestedReminderMinute(),
    );
    if (picked == null || !mounted) return;
    setState(() => _reminderMinute = picked);
    await ensureRemindersAllowed(context);
  }

  /// A starting time that fits the chosen part of the day.
  int _suggestedReminderMinute() => switch (_timeOfDay) {
    HabitTimeOfDay.morning => 7 * 60 + 30,
    HabitTimeOfDay.day => 13 * 60,
    HabitTimeOfDay.night => 21 * 60,
    HabitTimeOfDay.anytime => 18 * 60,
  };

  void _applyTemplate(HabitTemplate t) {
    setState(() {
      _nameController.text = t.name;
      _descController.text = t.why;
      _parameterType = t.type;
      _targetController.text = _formatNumber(t.target);
      _unitController.text = t.unit;
      _iconName = t.iconName;
      _colorHex = t.colorHex;
      _timeOfDay = t.timeOfDay;
      _category = t.category;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _targetController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  String _formatNumber(double val) {
    return val == val.roundToDouble() ? val.toInt().toString() : val.toString();
  }

  void _applyPreset(_ParameterPreset preset) {
    setState(() {
      _targetController.text = _formatNumber(preset.target);
      _unitController.text = preset.unit;
    });
  }

  void _onParameterChanged(HabitParameterType next) {
    setState(() {
      _parameterType = next;
      switch (next) {
        case HabitParameterType.boolean:
          _targetController.text = '1';
          _unitController.text = '';
        case HabitParameterType.count:
          _targetController.text = '8';
          _unitController.text = 'glasses';
        case HabitParameterType.duration:
          _targetController.text = '30';
          _unitController.text = 'min';
        case HabitParameterType.scale:
          _targetController.text = '5';
          _unitController.text = '/ 5';
      }
    });
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final parsedTarget =
        _parameterType == HabitParameterType.boolean
            ? 1.0
            : (double.tryParse(_targetController.text.trim()) ?? 1.0);

    Navigator.of(context).pop(
      HabitFormResult(
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        iconName: _iconName,
        colorHex: _colorHex,
        parameterType: _parameterType,
        targetValue: parsedTarget <= 0 ? 1.0 : parsedTarget,
        unit: _unitController.text.trim(),
        category: _category,
        timeOfDay: _timeOfDay,
        restDaysPerMonth: _restDays,
        reminderMinute: _reminderMinute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final isEditing = widget.initialHabit != null;
    final rawAccent = parseHexColor(_colorHex);
    final accent = palette.resolveAccent(rawAccent);
    final presets =
        _presetsByType[_parameterType] ?? const <_ParameterPreset>[];

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 20),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: palette.borderHairline,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  isEditing ? 'Edit habit' : 'New habit',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                if (!isEditing) ...[
                  const SizedBox(height: 14),
                  Text(
                    'START FROM',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 48,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: habitTemplates.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final t = habitTemplates[i];
                        return ActionChip(
                          avatar: Icon(
                            habitIconFor(t.iconName),
                            size: 18,
                            color: palette.resolveAccent(
                              parseHexColor(t.colorHex),
                            ),
                          ),
                          label: Text(t.name),
                          onPressed: () => _applyTemplate(t),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: 'Habit name',
                    hintText: 'e.g. Deep Reading, Morning Walk',
                    filled: true,
                    fillColor: palette.bgSubtle,
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Give your habit a name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: 'Short cue or why (optional)',
                    hintText: 'e.g. 20 pages before bed',
                    filled: true,
                    fillColor: palette.bgSubtle,
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'WHEN IN THE DAY?',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final time in HabitTimeOfDay.values) ...[
                      Expanded(
                        child: _TimeOfDayTile(
                          time: time,
                          selected: _timeOfDay == time,
                          onTap: () => setState(() => _timeOfDay = time),
                        ),
                      ),
                      if (time != HabitTimeOfDay.values.last)
                        const SizedBox(width: 8),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Rest days a month',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            'Days off that keep your streak',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Fewer rest days',
                      onPressed:
                          _restDays > 0
                              ? () => setState(() => _restDays--)
                              : null,
                      icon: const Icon(Icons.remove_rounded),
                    ),
                    Text(
                      '$_restDays',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    IconButton(
                      tooltip: 'More rest days',
                      onPressed:
                          _restDays < 8
                              ? () => setState(() => _restDays++)
                              : null,
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                HabitReminderRow(
                  minute: _reminderMinute,
                  onPick: _pickReminder,
                  onClear: () => setState(() => _reminderMinute = null),
                ),
                const SizedBox(height: 18),
                Text('CATEGORY', style: Theme.of(context).textTheme.labelSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final cat in habitCategoryPresets)
                      ChoiceChip(
                        label: Text(cat),
                        selected: _category == cat,
                        onSelected: (_) => setState(() => _category = cat),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  'TRACKING PARAMETER',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final type in HabitParameterType.values)
                      ChoiceChip(
                        label: Text(type.label),
                        selected: _parameterType == type,
                        onSelected: (_) => _onParameterChanged(type),
                      ),
                  ],
                ),
                if (presets.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Quick presets (or customize below)',
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final preset in presets)
                        ActionChip(
                          label: Text(preset.label),
                          backgroundColor:
                              (_targetController.text.trim() ==
                                          _formatNumber(preset.target) &&
                                      _unitController.text.trim() ==
                                          preset.unit)
                                  ? palette.iconTileFill(rawAccent)
                                  : palette.bgSubtle,
                          side: BorderSide(
                            color:
                                (_targetController.text.trim() ==
                                            _formatNumber(preset.target) &&
                                        _unitController.text.trim() ==
                                            preset.unit)
                                    ? accent
                                    : palette.borderHairline,
                          ),
                          onPressed: () => _applyPreset(preset),
                        ),
                    ],
                  ),
                ],
                if (_parameterType != HabitParameterType.boolean) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _targetController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: 'Daily target',
                            filled: true,
                            fillColor: palette.bgSubtle,
                            border: const OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(12),
                              ),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          validator: (value) {
                            final parsed = double.tryParse(value?.trim() ?? '');
                            if (parsed == null || parsed <= 0) {
                              return 'Enter > 0';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _unitController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: 'Unit',
                            hintText: 'min, pages, glasses',
                            filled: true,
                            fillColor: palette.bgSubtle,
                            border: const OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(12),
                              ),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 18),
                Text(
                  'COLOUR · ${_colorName(_colorHex)}',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: habitColorHexOptions.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 6,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  itemBuilder: (context, index) {
                    final hex = habitColorHexOptions[index];
                    final selected = _colorHex == hex;
                    final swatch = parseHexColor(hex);
                    return GestureDetector(
                      onTap: () => setState(() => _colorHex = hex),
                      child: Semantics(
                        button: true,
                        selected: selected,
                        label: _colorName(hex),
                        child: Container(
                          decoration: BoxDecoration(
                            color: swatch,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color:
                                  selected
                                      ? palette.textPrimary
                                      : palette.borderHairline,
                              width: selected ? 2.6 : 1,
                            ),
                          ),
                          child:
                              selected
                                  ? Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                    color: palette.inkOnAccent(swatch),
                                  )
                                  : null,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),
                Text('ICON', style: Theme.of(context).textTheme.labelSmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final entry in habitIconCatalog.entries)
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => setState(() => _iconName = entry.key),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color:
                                _iconName == entry.key
                                    ? palette.iconTileFill(rawAccent)
                                    : palette.bgSubtle,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color:
                                  _iconName == entry.key
                                      ? accent
                                      : palette.borderHairline,
                            ),
                          ),
                          child: Icon(
                            entry.value,
                            size: 22,
                            color:
                                _iconName == entry.key
                                    ? accent
                                    : palette.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: palette.inkOnAccent(accent),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    onPressed: _submit,
                    child: Text(
                      isEditing ? 'Save changes' : 'Begin this habit',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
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

String _colorName(String hex) {
  for (final (value, name) in KansoDyes.named) {
    if (value.toUpperCase() == hex.toUpperCase()) return name;
  }
  return 'Pastel';
}

class _TimeOfDayTile extends StatelessWidget {
  const _TimeOfDayTile({
    required this.time,
    required this.selected,
    required this.onTap,
  });

  final HabitTimeOfDay time;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final dye = palette.resolveAccent(time.dye);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? palette.invertedSurface : palette.bgSubtle,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color:
                  selected ? palette.invertedSurface : palette.borderHairline,
            ),
          ),
          child: Column(
            children: [
              Icon(
                time.icon,
                size: 20,
                color: selected ? palette.onInvertedSurface : dye,
              ),
              const SizedBox(height: 4),
              Text(
                time.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color:
                      selected
                          ? palette.onInvertedSurface
                          : palette.textPrimary,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
