import 'package:flutter/material.dart';

import '../../../core/theme/kanso_colors.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Habits')),
      body: const SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.grid_view_rounded,
                  size: 48,
                  color: KansoColors.matchaSage,
                ),
                SizedBox(height: 16),
                Text(
                  'Kanso Habits',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 8),
                Text(
                  'Multi-parameter habits, pastel heatmaps, calendar & day notes arrive in Phase 2.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: KansoColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
