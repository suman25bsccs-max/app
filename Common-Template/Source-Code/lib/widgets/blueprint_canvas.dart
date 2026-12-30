import 'package:flutter/material.dart';

import '../models/floor_plan.dart';
import '../models/sensor.dart';
import '../theme/app_theme.dart';

class BlueprintCanvas extends StatelessWidget {
  const BlueprintCanvas({
    super.key,
    required this.floor,
    required this.sensors,
    required this.selectedSensorId,
    required this.onSelectSensor,
    this.isPlacementMode = false,
    this.onTapBlueprint,
  });

  final HouseFloor floor;
  final List<WaterSensor> sensors;
  final String? selectedSensorId;
  final ValueChanged<WaterSensor> onSelectSensor;
  final bool isPlacementMode;
  final ValueChanged<Offset>? onTapBlueprint;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 10,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF09172E),
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(
            color: isPlacementMode
                ? AppColors.emerald
                : AppColors.skyBlue.withValues(alpha: 0.35),
            width: isPlacementMode ? 2.0 : 1.5,
          ),
          boxShadow: AppShadows.elevated,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.md - 1),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: isPlacementMode && onTapBlueprint != null
                    ? (details) {
                        final nx =
                            (details.localPosition.dx / width).clamp(0.06, 0.94);
                        final ny =
                            (details.localPosition.dy / height).clamp(0.10, 0.90);
                        onTapBlueprint!(Offset(nx, ny));
                      }
                    : null,
                child: Stack(
                  children: [
                    CustomPaint(
                      size: Size(width, height),
                      painter: _BlueprintPainter(floor: floor),
                    ),
                    for (final sensor in sensors)
                      _SensorMarker(
                        sensor: sensor,
                        left: sensor.x * width,
                        top: sensor.y * height,
                        isSelected: sensor.id == selectedSensorId,
                        onTap: () => onSelectSensor(sensor),
                      ),
                    if (isPlacementMode)
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.emerald.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.add_location_alt_rounded,
                                size: 15,
                                color: AppColors.pureWhite,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Tap any room to place sensor',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.pureWhite,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SensorMarker extends StatelessWidget {
  const _SensorMarker({
    required this.sensor,
    required this.left,
    required this.top,
    required this.isSelected,
    required this.onTap,
  });

  final WaterSensor sensor;
  final double left;
  final double top;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (sensor.status) {
      SensorStatus.active => AppColors.emerald,
      SensorStatus.leakDetected => AppColors.crimson,
      SensorStatus.offline => AppColors.amber,
    };

    return Positioned(
      left: left - 20,
      top: top - 20,
      child: GestureDetector(
        onTap: onTap,
        child: Tooltip(
          message: '${sensor.name} (${sensor.room})',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: sensor.hasLeak ? 0.28 : 0.20),
                  border: Border.all(
                    color: isSelected ? AppColors.pureWhite : color,
                    width: isSelected ? 2.5 : 1.8,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.55),
                      blurRadius: sensor.hasLeak ? 14 : 8,
                    ),
                  ],
                ),
                child: Icon(
                  sensor.hasLeak
                      ? Icons.water_damage_rounded
                      : sensor.status == SensorStatus.offline
                          ? Icons.sensors_off_rounded
                          : Icons.sensors_rounded,
                  color: AppColors.pureWhite,
                  size: 18,
                ),
              ),
              const SizedBox(height: 3),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.navyDeep.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: color.withValues(alpha: 0.55)),
                ),
                child: Text(
                  sensor.id,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.pureWhite,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BlueprintPainter extends CustomPainter {
  const _BlueprintPainter({required this.floor});

  final HouseFloor floor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppColors.skyBlue.withValues(alpha: 0.08)
      ..strokeWidth = 1;

    const step = 28.0;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Outer structural boundary
    final outerRect = Rect.fromLTWH(
      size.width * 0.03,
      size.height * 0.05,
      size.width * 0.94,
      size.height * 0.90,
    );
    final outerWallPaint = Paint()
      ..color = AppColors.skyBlue.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(outerRect, const Radius.circular(8)),
      outerWallPaint,
    );

    // Rooms
    for (final room in floor.rooms) {
      final rect = Rect.fromLTWH(
        room.bounds.left * size.width,
        room.bounds.top * size.height,
        room.bounds.width * size.width,
        room.bounds.height * size.height,
      );

      final fillPaint = Paint()
        ..color = room.isWetZone
            ? AppColors.skyBlue.withValues(alpha: 0.12)
            : AppColors.navySurface.withValues(alpha: 0.55);
      canvas.drawRect(rect, fillPaint);

      final wallPaint = Paint()
        ..color = room.isWetZone
            ? AppColors.skyBlue.withValues(alpha: 0.55)
            : AppColors.pureWhite.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4;
      canvas.drawRect(rect, wallPaint);

      final textPainter = TextPainter(
        text: TextSpan(
          text: room.name.toUpperCase(),
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: room.isWetZone
                ? const Color(0xFF7DD3FC)
                : AppColors.pureWhite.withValues(alpha: 0.72),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: rect.width - 12);

      textPainter.paint(
        canvas,
        Offset(rect.left + 8, rect.top + 8),
      );
    }

    // Water pipe lines
    for (final pipe in floor.pipes) {
      if (pipe.points.length < 2) continue;
      final path = Path()
        ..moveTo(
          pipe.points.first.dx * size.width,
          pipe.points.first.dy * size.height,
        );
      for (final point in pipe.points.skip(1)) {
        path.lineTo(point.dx * size.width, point.dy * size.height);
      }

      final pipePaint = Paint()
        ..color = pipe.isMainLine
            ? AppColors.skyBlue.withValues(alpha: 0.85)
            : const Color(0xFF38BDF8).withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = pipe.isMainLine ? 3.2 : 2.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(path, pipePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BlueprintPainter oldDelegate) {
    return oldDelegate.floor.floorNumber != floor.floorNumber;
  }
}
