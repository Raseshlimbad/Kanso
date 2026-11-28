import 'package:flutter/material.dart';

import '../../../core/theme/kanso_colors.dart';

class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Journal')),
      body: const SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.book_rounded,
                  size: 48,
                  color: KansoColors.softLavender,
                ),
                SizedBox(height: 16),
                Text(
                  'Smart Daily Journal',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 8),
                Text(
                  'Daily reflections with automatic habit & idea snapshots arrive in Phase 4.',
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
