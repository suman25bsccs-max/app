import 'package:flutter/material.dart';

import '../models/sensor.dart';
import '../theme/app_theme.dart';
import 'status_badge.dart';

class SensorVisualStatus {
  const SensorVisualStatus({
    required this.label,
    required this.color,
    required this.backgroundColor,
    required this.icon,
  });

  final String label;
  final Color color;
  final Color backgroundColor;
  final IconData icon;
}

SensorVisualStatus resolveSensorVisualStatus(WaterSensor sensor) {
  if (sensor.status == SensorStatus.leakDetected) {
    return const SensorVisualStatus(
      label: 'Leakage',
      color: AppColors.crimson,
      backgroundColor: AppColors.crimsonSoft,
      icon: Icons.water_damage_rounded,
    );
  }
  if (sensor.status == SensorStatus.offline) {
    return const SensorVisualStatus(
      label: 'Offline',
      color: AppColors.mutedSlate,
      backgroundColor: Color(0xFFF1F5F9),
      icon: Icons.sensors_off_rounded,
    );
  }
  if (sensor.batteryPercent <= 20) {
    return const SensorVisualStatus(
      label: 'Low Battery',
      color: Color(0xFFEAB308),
      backgroundColor: AppColors.amberSoft,
      icon: Icons.battery_alert_rounded,
    );
  }
  return const SensorVisualStatus(
    label: 'Normal',
    color: AppColors.emerald,
    backgroundColor: AppColors.emeraldSoft,
    icon: Icons.sensors_rounded,
  );
}

StatusBadge buildSensorStatusBadge(WaterSensor sensor) {
  final visual = resolveSensorVisualStatus(sensor);
  return StatusBadge(
    label: visual.label,
    color: visual.color,
    backgroundColor: visual.backgroundColor,
    icon: visual.icon,
  );
}
