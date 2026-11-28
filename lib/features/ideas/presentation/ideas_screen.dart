import 'package:flutter/material.dart';

import '../../../core/theme/kanso_colors.dart';

class IdeasScreen extends StatelessWidget {
  const IdeasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ideas')),
      body: const SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lightbulb_rounded,
                  size: 48,
                  color: KansoColors.warmPeach,
                ),
                SizedBox(height: 16),
                Text(
                  'Quick Idea Dumps',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 8),
                Text(
                  'Fast-capture pastel idea cards, tags & pinning arrive in Phase 3.',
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
