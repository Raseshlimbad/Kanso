import 'package:flutter/material.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../domain/habit.dart';
import '../habit_icons.dart';

class HabitFormResult {
  const HabitFormResult({
    required this.name,
    required this.description,
    required this.iconName,
    required this.colorHex,
    required this.parameterType,
    required this.targetValue,
    required this.unit,
  });

  final String name;
  final String description;
  final String iconName;
  final String colorHex;
  final HabitParameterType parameterType;
  final double targetValue;
  final String unit;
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
}) {
  return showModalBottomSheet<HabitFormResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: KansoColors.bgCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => _HabitFormSheet(initialHabit: initialHabit),
  );
}

class _HabitFormSheet extends StatefulWidget {
  const _HabitFormSheet({this.initialHabit});

  final Habit? initialHabit;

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

  @override
  void initState() {
    super.initState();
    final h = widget.initialHabit;
    _nameController = TextEditingController(text: h?.name ?? '');
    _descController = TextEditingController(text: h?.description ?? '');
    _parameterType = h?.parameterType ?? HabitParameterType.boolean;
    _targetController = TextEditingController(
      text: h != null ? _formatNumber(h.targetValue) : '1',
    );
    _unitController = TextEditingController(text: h?.unit ?? '');
    _colorHex = h?.colorHex ?? habitPastelHexOptions.first;
    _iconName = h?.iconName ?? 'check_circle';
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isEditing = widget.initialHabit != null;
    final accent = parseHexColor(_colorHex);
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
                      color: KansoColors.borderHairline,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  isEditing ? 'Edit Habit' : 'New Habit',
                  style: Theme.of(
                    context,
                  ).textTheme.headlineMedium?.copyWith(fontSize: 22),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Habit name',
                    hintText: 'e.g. Deep Reading, Morning Walk',
                    filled: true,
                    fillColor: KansoColors.bgSubtle,
                    border: OutlineInputBorder(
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
                  decoration: const InputDecoration(
                    labelText: 'Short cue or why (optional)',
                    hintText: 'e.g. 20 pages before bed',
                    filled: true,
                    fillColor: KansoColors.bgSubtle,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Tracking parameter',
                  style: TextStyle(
                    fontSize: 13,
                    color: KansoColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final type in HabitParameterType.values)
                      ChoiceChip(
                        label: Text(_parameterLabel(type)),
                        selected: _parameterType == type,
                        selectedColor: accent.withValues(alpha: 0.25),
                        onSelected: (_) => _onParameterChanged(type),
                      ),
                  ],
                ),
                if (presets.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Quick presets (or customize below)',
                    style: TextStyle(
                      fontSize: 12,
                      color: KansoColors.textSecondary,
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
                                  ? accent.withValues(alpha: 0.22)
                                  : KansoColors.bgSubtle,
                          side: BorderSide(
                            color:
                                (_targetController.text.trim() ==
                                            _formatNumber(preset.target) &&
                                        _unitController.text.trim() ==
                                            preset.unit)
                                    ? accent
                                    : KansoColors.borderHairline,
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
                          decoration: const InputDecoration(
                            labelText: 'Daily target',
                            filled: true,
                            fillColor: KansoColors.bgSubtle,
                            border: OutlineInputBorder(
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
                          decoration: const InputDecoration(
                            labelText: 'Unit',
                            hintText: 'min, pages, glasses',
                            filled: true,
                            fillColor: KansoColors.bgSubtle,
                            border: OutlineInputBorder(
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
                const Text(
                  'Pastel accent',
                  style: TextStyle(
                    fontSize: 13,
                    color: KansoColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final hex in habitPastelHexOptions)
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: GestureDetector(
                          onTap: () => setState(() => _colorHex = hex),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: parseHexColor(hex),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color:
                                    _colorHex == hex
                                        ? KansoColors.textPrimary
                                        : Colors.transparent,
                                width: 2.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                const Text(
                  'Icon',
                  style: TextStyle(
                    fontSize: 13,
                    color: KansoColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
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
                                    ? accent.withValues(alpha: 0.22)
                                    : KansoColors.bgSubtle,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color:
                                  _iconName == entry.key
                                      ? accent
                                      : KansoColors.borderHairline,
                            ),
                          ),
                          child: Icon(
                            entry.value,
                            size: 22,
                            color:
                                _iconName == entry.key
                                    ? accent
                                    : KansoColors.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: KansoColors.bgCanvas,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _submit,
                    child: Text(
                      isEditing ? 'Save Changes' : 'Create Habit',
                      style: const TextStyle(fontWeight: FontWeight.w600),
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

  String _parameterLabel(HabitParameterType type) {
    return switch (type) {
      HabitParameterType.boolean => 'Yes / No',
      HabitParameterType.count => 'Count',
      HabitParameterType.duration => 'Duration',
      HabitParameterType.scale => '1–5 Scale',
    };
  }
}
