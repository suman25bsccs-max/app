import 'package:flutter/material.dart';

import '../models/sensor.dart';
import '../services/leak_monitor_service.dart';
import '../theme/app_theme.dart';

Future<bool> confirmAndRemoveSensor({
  required BuildContext context,
  required LeakMonitorService service,
  required WaterSensor sensor,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Remove Sensor'),
      content: Text(
        'Remove "${sensor.name}" (${sensor.id}) from ${sensor.room} on Floor ${sensor.floor}? This action cannot be undone.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.crimson,
          ),
          icon: const Icon(Icons.delete_outline_rounded, size: 18),
          label: const Text('Remove'),
        ),
      ],
    ),
  );

  if (confirmed == true) {
    service.removeSensor(sensor.id);
    return true;
  }
  return false;
}
