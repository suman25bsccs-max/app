import 'package:flutter/material.dart';

import '../models/sensor.dart';
import '../theme/app_theme.dart';
import 'status_badge.dart';

Future<void> showSensorDetailsDialog({
  required BuildContext context,
  required WaterSensor sensor,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final isOnline = sensor.isOnline;
      final isLowBattery = sensor.batteryPercent <= 20;
      final connectionLabel =
          isOnline ? 'Connected • LoRaWAN' : 'Offline • No Signal';
      final leakageLabel = sensor.hasLeak
          ? 'Leak Detected (${sensor.moistureLevel}% moisture)'
          : isOnline
              ? 'Normal • Dry (${sensor.moistureLevel}% moisture)'
              : 'Unavailable (Sensor Offline)';

      return AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.sensors_rounded, color: AppColors.royalBlue),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                sensor.name,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DetailRow(label: 'Sensor ID', value: sensor.id),
              const Divider(height: 20),
              _DetailRow(label: 'Name', value: sensor.name),
              const Divider(height: 20),
              _DetailRow(
                label: 'Location',
                value:
                    'Floor ${sensor.floor} • ${sensor.room} (${(sensor.x * 100).round()}%, ${(sensor.y * 100).round()}%)',
              ),
              const Divider(height: 20),
              _DetailRow(
                label: 'Battery',
                valueWidget: StatusBadge(
                  label: '${sensor.batteryPercent}%'
                      '${isLowBattery ? ' (Low)' : ''}',
                  color: isLowBattery ? AppColors.amber : AppColors.emerald,
                  backgroundColor: isLowBattery
                      ? AppColors.amberSoft
                      : AppColors.emeraldSoft,
                ),
              ),
              const Divider(height: 20),
              _DetailRow(
                label: 'Connection',
                valueWidget: StatusBadge(
                  label: connectionLabel,
                  color: isOnline ? AppColors.emerald : AppColors.mutedSlate,
                ),
              ),
              const Divider(height: 20),
              _DetailRow(
                label: 'Leakage Status',
                valueWidget: StatusBadge(
                  label: leakageLabel,
                  color: sensor.hasLeak
                      ? AppColors.crimson
                      : isOnline
                          ? AppColors.emerald
                          : AppColors.mutedSlate,
                ),
              ),
              const Divider(height: 20),
              _DetailRow(
                label: 'Flow Rate',
                value: '${sensor.flowRateLpm} L/min',
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      );
    },
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    this.value,
    this.valueWidget,
  });

  final String label;
  final String? value;
  final Widget? valueWidget;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 115,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: valueWidget ??
                Text(
                  value ?? '',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
          ),
        ),
      ],
    );
  }
}
