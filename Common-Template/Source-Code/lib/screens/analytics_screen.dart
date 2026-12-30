import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/leak_monitor_service.dart';
import '../theme/app_theme.dart';
import '../widgets/monitoring_stat_card.dart';
import '../widgets/premium_card.dart';

enum _UsageRange { daily, weekly }

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({
    super.key,
    required this.service,
  });

  final LeakMonitorService service;

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  _UsageRange _range = _UsageRange.weekly;

  static const _dailyLiters = [
    ('00h', 12.0),
    ('04h', 8.0),
    ('08h', 68.0),
    ('12h', 52.0),
    ('16h', 44.0),
    ('20h', 89.0),
    ('24h', 39.0),
  ];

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
    final sensors = widget.service.sensors;
    final onlineSensors = sensors.where((s) => s.isOnline).toList();
    final uptime = sensors.isEmpty
        ? 0
        : ((onlineSensors.length / sensors.length) * 100).round();
    final avgMoisture = onlineSensors.isEmpty
        ? 0
        : (onlineSensors.fold<int>(0, (sum, s) => sum + s.moistureLevel) /
                onlineSensors.length)
            .round();
    final peakFlow = sensors.isEmpty
        ? 0.0
        : sensors.map((s) => s.flowRateLpm).reduce(math.max);
    final lowBatteryCount =
        sensors.where((s) => s.batteryPercent <= 20).length;

    final data = _range == _UsageRange.daily ? _dailyLiters : _weeklyLiters;
    final maxVal = _range == _UsageRange.daily ? 110.0 : 400.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final cols = width >= 1000
                  ? 4
                  : width >= 600
                      ? 2
                      : 1;
              final cardWidth = (width - (cols - 1) * AppSpacing.md) / cols;

              return Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: MonitoringStatCard(
                      title: 'Sensor Uptime',
                      value: '$uptime%',
                      subtitle:
                          '${onlineSensors.length}/${sensors.length} nodes reporting',
                      icon: Icons.network_check_rounded,
                      accentColor: AppColors.emerald,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: MonitoringStatCard(
                      title: 'Avg Moisture',
                      value: '$avgMoisture%',
                      subtitle: 'Across active floor zones',
                      icon: Icons.water_drop_outlined,
                      accentColor: AppColors.skyBlue,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: MonitoringStatCard(
                      title: 'Peak Node Flow',
                      value: '${peakFlow.toStringAsFixed(1)} L/m',
                      subtitle: 'Highest single-sensor draw',
                      icon: Icons.speed_rounded,
                      accentColor: AppColors.royalBlue,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: MonitoringStatCard(
                      title: 'Low Battery Nodes',
                      value: '$lowBatteryCount',
                      subtitle: lowBatteryCount > 0
                          ? 'Replacement recommended'
                          : 'All batteries healthy',
                      icon: Icons.battery_alert_rounded,
                      accentColor: lowBatteryCount > 0
                          ? AppColors.amber
                          : AppColors.emerald,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          PremiumCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isCompact = constraints.maxWidth < 520;
                    final title = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _range == _UsageRange.daily
                              ? 'Daily Water Consumption'
                              : 'Weekly Water Consumption',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _range == _UsageRange.daily
                              ? '24-hour metered flow across all 3 floors (Liters)'
                              : '7-day metered flow across all 3 floors (Liters)',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    );

                    final toggle = SegmentedButton<_UsageRange>(
                      segments: const [
                        ButtonSegment(
                          value: _UsageRange.daily,
                          label: Text('Daily'),
                        ),
                        ButtonSegment(
                          value: _UsageRange.weekly,
                          label: Text('Weekly'),
                        ),
                      ],
                      selected: {_range},
                      onSelectionChanged: (selection) {
                        setState(() => _range = selection.first);
                      },
                    );

                    if (isCompact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          title,
                          const SizedBox(height: AppSpacing.sm),
                          toggle,
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(child: title),
                        toggle,
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  height: 200,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: data.map((entry) {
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
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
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
                      sensorsCount:
                          widget.service.sensorsForFloor(floor).length,
                      flowLpm: widget.service
                          .sensorsForFloor(floor)
                          .fold<double>(0.0, (sum, s) => sum + s.flowRateLpm),
                      totalFlow: math.max(
                        widget.service.metrics.waterFlowLpm,
                        1.0,
                      ),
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
    required this.totalFlow,
  });

  final int floor;
  final int sensorsCount;
  final double flowLpm;
  final double totalFlow;

  @override
  Widget build(BuildContext context) {
    final ratio = (flowLpm / totalFlow).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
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
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            backgroundColor: Theme.of(context).colorScheme.outlineVariant,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.skyBlue),
          ),
        ),
      ],
    );
  }
}
