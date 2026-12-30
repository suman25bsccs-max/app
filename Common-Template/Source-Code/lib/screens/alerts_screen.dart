import 'package:flutter/material.dart';

import '../models/water_alert.dart';
import '../services/leak_monitor_service.dart';
import '../theme/app_theme.dart';
import '../widgets/premium_card.dart';
import '../widgets/status_badge.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({
    super.key,
    required this.service,
  });

  final LeakMonitorService service;

  @override
  Widget build(BuildContext context) {
    final alerts = service.alerts;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (alerts.isEmpty)
            const PremiumCard(
              child: Center(
                child: Text('No alerts recorded.'),
              ),
            )
          else
            ...alerts.map((alert) {
              final color = _severityColor(alert.severity);
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: PremiumCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  borderColor: alert.isResolved
                      ? AppColors.borderLight
                      : color.withValues(alpha: 0.45),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          alert.severity == AlertSeverity.critical
                              ? Icons.water_damage_rounded
                              : alert.severity == AlertSeverity.warning
                                  ? Icons.battery_alert_rounded
                                  : Icons.info_outline_rounded,
                          color: color,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  alert.title,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                StatusBadge(
                                  label: alert.isResolved
                                      ? 'Resolved'
                                      : alert.severity.name.toUpperCase(),
                                  color: alert.isResolved
                                      ? AppColors.emerald
                                      : color,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${alert.location} • Sensor ${alert.sensorId} • Flow ${alert.flowRateLpm} L/min',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (!alert.isResolved) ...[
                        const SizedBox(width: AppSpacing.sm),
                        FilledButton(
                          onPressed: () => service.resolveAlert(alert.id),
                          child: const Text('Resolve'),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Color _severityColor(AlertSeverity severity) {
    switch (severity) {
      case AlertSeverity.critical:
        return AppColors.crimson;
      case AlertSeverity.warning:
        return AppColors.amber;
      case AlertSeverity.info:
        return AppColors.skyBlue;
    }
  }
}
