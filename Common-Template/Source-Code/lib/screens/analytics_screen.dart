import 'package:flutter/material.dart';

import '../services/leak_monitor_service.dart';
import '../theme/app_theme.dart';
import '../widgets/premium_card.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({
    super.key,
    required this.service,
  });

  final LeakMonitorService service;

  static const _weeklyLiters = [
    ('Mon', 285.0),
    ('Tue', 310.0),
    ('Wed', 295.0),
    ('Thu', 340.0),
    ('Fri', 278.0),
    ('Sat', 365.0),
    ('Sun', 312.0),
  ];

  @override
  Widget build(BuildContext context) {
    final maxVal = 400.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PremiumCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '7-Day Water Consumption',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'Daily metered flow across all 3 residential floors (Liters)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  height: 190,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: _weeklyLiters.map((entry) {
                      final ratio = (entry.$2 / maxVal).clamp(0.1, 1.0);
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                '${entry.$2.toInt()}L',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 6),
                              Flexible(
                                child: FractionallySizedBox(
                                  heightFactor: ratio,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          AppColors.royalBlue,
                                          AppColors.skyBlue,
                                        ],
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                entry.$1,
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          PremiumCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Floor Flow Breakdown',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                for (var floor = 1; floor <= 3; floor++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _FloorFlowRow(
                      floor: floor,
                      sensorsCount: service.sensorsForFloor(floor).length,
                      flowLpm: service
                          .sensorsForFloor(floor)
                          .fold<double>(0.0, (sum, s) => sum + s.flowRateLpm),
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

class _FloorFlowRow extends StatelessWidget {
  const _FloorFlowRow({
    required this.floor,
    required this.sensorsCount,
    required this.flowLpm,
  });

  final int floor;
  final int sensorsCount;
  final double flowLpm;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Floor $floor ($sensorsCount sensors)',
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        Text(
          '${flowLpm.toStringAsFixed(1)} L/min',
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ],
    );
  }
}
