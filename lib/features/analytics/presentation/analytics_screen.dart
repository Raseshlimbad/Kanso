import 'package:flutter/material.dart';

import '../../../core/theme/kanso_colors.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: const SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.insights_rounded,
                  size: 48,
                  color: KansoColors.powderSky,
                ),
                SizedBox(height: 16),
                Text(
                  'Smart Self-Analytics',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 8),
                Text(
                  'Monthly analysis & custom date-range dashboards arrive in Phase 5.',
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
