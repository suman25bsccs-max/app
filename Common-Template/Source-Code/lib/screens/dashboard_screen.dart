import 'package:flutter/material.dart';

import '../services/leak_monitor_service.dart';
import '../theme/app_theme.dart';
import '../widgets/monitoring_stat_card.dart';
import '../widgets/premium_card.dart';
import '../widgets/status_badge.dart';
import '../widgets/valve_control_card.dart';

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
    final activePercent = metrics.totalSensors == 0
        ? 0
        : ((metrics.activeSensors / metrics.totalSensors) * 100).round();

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
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 560;
                return Flex(
                  direction: isCompact ? Axis.vertical : Axis.horizontal,
                  crossAxisAlignment: isCompact
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: AppColors.royalBlue.withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.shield_rounded,
                            color: AppColors.skyBlue,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Column(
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
                              '3-floor smart plumbing telemetry active',
                              style: TextStyle(
                                fontSize: 13,
                                color:
                                    AppColors.pureWhite.withValues(alpha: 0.78),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (isCompact)
                      const SizedBox(height: AppSpacing.md)
                    else
                      const Spacer(),
                    FilledButton.icon(
                      onPressed: onNavigateToBlueprint,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.skyBlue,
                        foregroundColor: AppColors.navyDeep,
                      ),
                      icon: const Icon(Icons.layers_rounded, size: 18),
                      label: const Text('Open 3-Floor Blueprint'),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final columns = width >= 1080
                  ? 4
                  : width >= 620
                      ? 2
                      : 1;
              final cardWidth =
                  (width - (columns - 1) * AppSpacing.md) / columns;

              return Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: MonitoringStatCard(
                      title: 'Total Sensors',
                      value: '${metrics.totalSensors}',
                      subtitle: 'Deployed across 3 floors',
                      icon: Icons.sensors_rounded,
                      accentColor: AppColors.royalBlue,
                      badgeText: '3 Floors',
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: MonitoringStatCard(
                      title: 'Active Sensors',
                      value: '${metrics.activeSensors}',
                      subtitle: '$activePercent% network uptime',
                      icon: Icons.wifi_tethering_rounded,
                      accentColor: AppColors.emerald,
                      badgeText: 'Online',
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: MonitoringStatCard(
                      title: 'Detected Leaks',
                      value: '${metrics.detectedLeaks}',
                      subtitle: metrics.detectedLeaks > 0
                          ? 'Tap to inspect active alerts'
                          : 'No active leaks detected',
                      icon: Icons.water_damage_rounded,
                      accentColor: metrics.detectedLeaks > 0
                          ? AppColors.crimson
                          : AppColors.emerald,
                      badgeText:
                          metrics.detectedLeaks > 0 ? 'Action Needed' : 'Safe',
                      highlightBorder: metrics.detectedLeaks > 0,
                      onTap: onNavigateToAlerts,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: MonitoringStatCard(
                      title: 'Water Flow',
                      value: '${metrics.waterFlowLpm} L/m',
                      subtitle:
                          'Today: ${metrics.dailyUsageLiters.toStringAsFixed(0)} L total',
                      icon: Icons.waves_rounded,
                      accentColor: AppColors.skyBlue,
                      badgeText: '${metrics.pressureBar} bar',
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 860;
              final valveCard = ValveControlCard(
                valveState: metrics.valveState,
                pressureBar: metrics.pressureBar,
                autoShutoffEnabled: metrics.autoShutoffEnabled,
                autoShutoffTriggered: service.autoShutoffTriggered,
                onToggleValve: service.toggleValve,
                onSetValveOpen: service.setValveOpen,
              );

              final floorSummaryCard = PremiumCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Floor Protection Status',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: onNavigateToBlueprint,
                          child: const Text('View Blueprint'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final floor in LeakMonitorService.houseFloors) ...[
                      _FloorStatusTile(
                        floorLabel: floor.name,
                        sensorCount:
                            service.sensorsForFloor(floor.floorNumber).length,
                        leakCount: service.leaksOnFloor(floor.floorNumber),
                      ),
                      if (floor.floorNumber < 3)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Divider(),
                        ),
                    ],
                  ],
                ),
              );

              if (!isWide) {
                return Column(
                  children: [
                    valveCard,
                    const SizedBox(height: AppSpacing.md),
                    floorSummaryCard,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 4, child: valveCard),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(flex: 6, child: floorSummaryCard),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FloorStatusTile extends StatelessWidget {
  const _FloorStatusTile({
    required this.floorLabel,
    required this.sensorCount,
    required this.leakCount,
  });

  final String floorLabel;
  final int sensorCount;
  final int leakCount;

  @override
  Widget build(BuildContext context) {
    final hasLeak = leakCount > 0;
    return Row(
      children: [
        Icon(
          Icons.layers_rounded,
          size: 18,
          color: hasLeak ? AppColors.crimson : AppColors.royalBlue,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(floorLabel, style: Theme.of(context).textTheme.titleSmall),
              Text(
                '$sensorCount monitored nodes',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        StatusBadge(
          label: hasLeak ? '$leakCount Leak' : 'Normal',
          color: hasLeak ? AppColors.crimson : AppColors.emerald,
          backgroundColor:
              hasLeak ? AppColors.crimsonSoft : AppColors.emeraldSoft,
        ),
      ],
    );
  }
}
