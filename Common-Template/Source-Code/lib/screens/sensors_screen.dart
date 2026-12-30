import 'package:flutter/material.dart';

import '../models/sensor.dart';
import '../services/leak_monitor_service.dart';
import '../theme/app_theme.dart';
import '../widgets/add_sensor_dialog.dart';
import '../widgets/edit_sensor_dialog.dart';
import '../widgets/premium_card.dart';
import '../widgets/sensor_actions.dart';
import '../widgets/sensor_details_dialog.dart';
import '../widgets/status_badge.dart';

class SensorsScreen extends StatefulWidget {
  const SensorsScreen({
    super.key,
    required this.service,
  });

  final LeakMonitorService service;

  @override
  State<SensorsScreen> createState() => _SensorsScreenState();
}

class _SensorsScreenState extends State<SensorsScreen> {
  int? _floorFilter;

  @override
  Widget build(BuildContext context) {
    final sensors = _floorFilter == null
        ? widget.service.sensors
        : widget.service.sensorsForFloor(_floorFilter!);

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
                    _FilterChipButton(
                      label: 'All Floors (${widget.service.sensors.length})',
                      selected: _floorFilter == null,
                      onTap: () => setState(() => _floorFilter = null),
                    ),
                    for (var floor = 1; floor <= 3; floor++)
                      _FilterChipButton(
                        label: 'Floor $floor',
                        selected: _floorFilter == floor,
                        onTap: () => setState(() => _floorFilter = floor),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              FilledButton.icon(
                onPressed: () {
                  showDialog<WaterSensor>(
                    context: context,
                    builder: (_) => AddSensorDialog(
                      service: widget.service,
                      initialFloor: _floorFilter ?? 1,
                    ),
                  );
                },
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Sensor'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth >= 900
                  ? 3
                  : constraints.maxWidth >= 580
                      ? 2
                      : 1;
              final itemWidth = (constraints.maxWidth -
                      (crossAxisCount - 1) * AppSpacing.md) /
                  crossAxisCount;

              return Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: sensors.map((sensor) {
                  final badge = _statusBadge(sensor.status);
                  return SizedBox(
                    width: itemWidth,
                    child: PremiumCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      borderColor: sensor.hasLeak
                          ? AppColors.crimson.withValues(alpha: 0.45)
                          : AppColors.borderLight,
                      onTap: () => showSensorDetailsDialog(
                        context: context,
                        sensor: sensor,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  sensor.name,
                                  style: Theme.of(context).textTheme.titleMedium,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              badge,
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${sensor.id} • ${sensor.room} (Floor ${sensor.floor})',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _MetricMini(
                                label: 'Moisture',
                                value: '${sensor.moistureLevel}%',
                              ),
                              _MetricMini(
                                label: 'Flow',
                                value: '${sensor.flowRateLpm} L/m',
                              ),
                              _MetricMini(
                                label: 'Battery',
                                value: '${sensor.batteryPercent}%',
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: sensor.status ==
                                          SensorStatus.offline
                                      ? null
                                      : () => widget.service
                                          .toggleSensorLeak(sensor.id),
                                  icon: Icon(
                                    sensor.hasLeak
                                        ? Icons.check_circle_outline_rounded
                                        : Icons.water_damage_outlined,
                                    size: 18,
                                  ),
                                  label: Text(
                                    sensor.hasLeak
                                        ? 'Clear Leak'
                                        : 'Simulate Leak',
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              IconButton(
                                tooltip: 'Edit sensor',
                                onPressed: () {
                                  showDialog<bool>(
                                    context: context,
                                    builder: (_) => EditSensorDialog(
                                      service: widget.service,
                                      sensor: sensor,
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  color: AppColors.royalBlue,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Remove sensor',
                                onPressed: () => confirmAndRemoveSensor(
                                  context: context,
                                  service: widget.service,
                                  sensor: sensor,
                                ),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: AppColors.crimson,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  StatusBadge _statusBadge(SensorStatus status) {
    switch (status) {
      case SensorStatus.active:
        return const StatusBadge(
          label: 'Active',
          color: AppColors.emerald,
          backgroundColor: AppColors.emeraldSoft,
        );
      case SensorStatus.leakDetected:
        return const StatusBadge(
          label: 'Leak',
          color: AppColors.crimson,
          backgroundColor: AppColors.crimsonSoft,
        );
      case SensorStatus.offline:
        return const StatusBadge(
          label: 'Offline',
          color: AppColors.amber,
          backgroundColor: AppColors.amberSoft,
        );
    }
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.royalBlue,
      backgroundColor: AppColors.pureWhite,
      labelStyle: TextStyle(
        color: selected ? AppColors.pureWhite : AppColors.slateText,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
      side: BorderSide(
        color: selected ? AppColors.royalBlue : AppColors.borderLight,
      ),
    );
  }
}

class _MetricMini extends StatelessWidget {
  const _MetricMini({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 2),
        Text(value, style: Theme.of(context).textTheme.titleSmall),
      ],
    );
  }
}
