import 'package:flutter/material.dart';

import '../models/floor_plan.dart';
import '../models/sensor.dart';
import '../theme/app_theme.dart';
import 'sensor_status_helper.dart';

class BlueprintCanvas extends StatefulWidget {
  const BlueprintCanvas({
    super.key,
    required this.floor,
    required this.sensors,
    required this.selectedSensorId,
    required this.onSelectSensor,
    this.isPlacementMode = false,
    this.isValveOpen = true,
    this.onTapBlueprint,
  });

  final HouseFloor floor;
  final List<WaterSensor> sensors;
  final String? selectedSensorId;
  final ValueChanged<WaterSensor> onSelectSensor;
  final bool isPlacementMode;
  final bool isValveOpen;
  final ValueChanged<Offset>? onTapBlueprint;

  @override
  State<BlueprintCanvas> createState() => _BlueprintCanvasState();
}

class _BlueprintCanvasState extends State<BlueprintCanvas>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flowController;

  @override
  void initState() {
    super.initState();
    _flowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    if (widget.isValveOpen) {
      _flowController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant BlueprintCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isValveOpen != oldWidget.isValveOpen) {
      if (widget.isValveOpen) {
        _flowController.repeat();
      } else {
        _flowController.stop();
      }
    }
  }

  @override
  void dispose() {
    _flowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 10,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF09172E),
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(
            color: widget.isPlacementMode
                ? AppColors.emerald
                : AppColors.skyBlue.withValues(alpha: 0.35),
            width: widget.isPlacementMode ? 2.0 : 1.5,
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
                onTapDown: widget.isPlacementMode && widget.onTapBlueprint != null
                    ? (details) {
                        final nx =
                            (details.localPosition.dx / width).clamp(0.06, 0.94);
                        final ny =
                            (details.localPosition.dy / height).clamp(0.10, 0.90);
                        widget.onTapBlueprint!(Offset(nx, ny));
                      }
                    : null,
                child: Stack(
                  children: [
                    AnimatedBuilder(
                      animation: _flowController,
                      builder: (context, _) {
                        return CustomPaint(
                          size: Size(width, height),
                          painter: _BlueprintPainter(
                            floor: widget.floor,
                            flowProgress: widget.isValveOpen
                                ? _flowController.value
                                : null,
                          ),
                        );
                      },
                    ),
                    for (final sensor in widget.sensors)
                      _SensorMarker(
                        sensor: sensor,
                        left: sensor.x * width,
                        top: sensor.y * height,
                        isSelected: sensor.id == widget.selectedSensorId,
                        onTap: () => widget.onSelectSensor(sensor),
                      ),
                    if (widget.isPlacementMode)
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
    final visual = resolveSensorVisualStatus(sensor);
    final color = visual.color;

    return Positioned(
      left: left - 20,
      top: top - 20,
      child: GestureDetector(
        onTap: onTap,
        child: Tooltip(
          message: '${sensor.name} (${sensor.room}) • ${visual.label}',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: sensor.hasLeak ? 0.28 : 0.22),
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
                  visual.icon,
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
  const _BlueprintPainter({
    required this.floor,
    required this.flowProgress,
  });

  final HouseFloor floor;
  final double? flowProgress;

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

      if (flowProgress != null) {
        for (final metric in path.computeMetrics()) {
          final tangent = metric.getTangentForOffset(
            metric.length * flowProgress!,
          );
          if (tangent != null) {
            canvas.drawCircle(
              tangent.position,
              4.0,
              Paint()..color = const Color(0xFFBAE6FD),
            );
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BlueprintPainter oldDelegate) {
    return oldDelegate.floor.floorNumber != floor.floorNumber ||
        oldDelegate.flowProgress != flowProgress;
  }
}
