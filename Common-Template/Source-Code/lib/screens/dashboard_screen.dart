import 'package:flutter/material.dart';

import '../services/leak_monitor_service.dart';
import '../theme/app_theme.dart';
import '../widgets/premium_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.service,
    required this.onNavigateToBlueprint,
    required this.onNavigateToAlerts,
  });

  final LeakMonitorService service;
  final VoidCallback onNavigateToBlueprint;
  final VoidCallback onNavigateToAlerts;

  @override
  Widget build(BuildContext context) {
    final metrics = service.metrics;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PremiumCard(
            gradient: const LinearGradient(
              colors: [AppColors.navyDark, AppColors.navySurface],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderColor: AppColors.navyElevated,
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.royalBlue.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                  ),
                  child: const Icon(
                    Icons.shield_rounded,
                    color: AppColors.skyBlue,
                    size: 28,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'LeakAlert Home Protection',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.pureWhite,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${metrics.activeSensors} of ${metrics.totalSensors} sensors online • ${metrics.waterFlowLpm} L/min live flow',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.pureWhite.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
