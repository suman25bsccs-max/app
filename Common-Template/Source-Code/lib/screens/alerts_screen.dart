import 'package:flutter/material.dart';

import '../models/water_alert.dart';
import '../services/leak_monitor_service.dart';
import '../theme/app_theme.dart';
import '../widgets/premium_card.dart';
import '../widgets/status_badge.dart';

enum _AlertFilter { all, active, resolved }

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({
    super.key,
    required this.service,
  });

  final LeakMonitorService service;

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  _AlertFilter _filter = _AlertFilter.all;

  @override
  Widget build(BuildContext context) {
    final allAlerts = widget.service.alerts;
    final filtered = switch (_filter) {
      _AlertFilter.all => allAlerts,
      _AlertFilter.active =>
        allAlerts.where((a) => !a.isResolved).toList(growable: false),
      _AlertFilter.resolved =>
        allAlerts.where((a) => a.isResolved).toList(growable: false),
    };
    final hasResolved = allAlerts.any((a) => a.isResolved);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    ChoiceChip(
                      label: Text('All (${allAlerts.length})'),
                      selected: _filter == _AlertFilter.all,
                      onSelected: (_) =>
                          setState(() => _filter = _AlertFilter.all),
                    ),
                    ChoiceChip(
                      label: Text(
                        'Active (${allAlerts.where((a) => !a.isResolved).length})',
                      ),
                      selected: _filter == _AlertFilter.active,
                      onSelected: (_) =>
                          setState(() => _filter = _AlertFilter.active),
                    ),
                    ChoiceChip(
                      label: Text(
                        'Resolved (${allAlerts.where((a) => a.isResolved).length})',
                      ),
                      selected: _filter == _AlertFilter.resolved,
                      onSelected: (_) =>
                          setState(() => _filter = _AlertFilter.resolved),
                    ),
                  ],
                ),
              ),
              if (hasResolved)
                TextButton.icon(
                  onPressed: widget.service.clearResolvedAlerts,
                  icon: const Icon(Icons.cleaning_services_outlined, size: 18),
                  label: const Text('Clear Resolved'),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (filtered.isEmpty)
            const PremiumCard(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Text('No alerts match the selected filter.'),
                ),
              ),
            )
          else
            ...filtered.map((alert) {
              final color = _severityColor(alert.severity);
              final statusLabel = alert.isResolved
                  ? 'Resolved'
                  : alert.severity == AlertSeverity.critical
                      ? 'Active Leak'
                      : alert.severity == AlertSeverity.warning
                          ? 'Warning'
                          : 'Info';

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
                                  alert.sensorName,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                StatusBadge(
                                  label: statusLabel,
                                  color: alert.isResolved
                                      ? AppColors.emerald
                                      : color,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              alert.title,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${alert.location} • ${alert.sensorId} • ${_formatTimestamp(alert.timestamp)} • ${alert.flowRateLpm} L/min',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (!alert.isResolved) ...[
                        const SizedBox(width: AppSpacing.sm),
                        FilledButton(
                          onPressed: () => widget.service.resolveAlert(alert.id),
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

  String _formatTimestamp(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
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
