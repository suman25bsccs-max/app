import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/floor_plan.dart';
import '../models/sensor.dart';
import '../theme/app_theme.dart';
import 'sensor_status_helper.dart';

class House3DView extends StatefulWidget {
  const House3DView({
    super.key,
    required this.floors,
    required this.sensors,
    required this.selectedFloor,
    required this.selectedSensorId,
    required this.isValveOpen,
    required this.onSelectFloor,
    required this.onSelectSensor,
  });

  final List<HouseFloor> floors;
  final List<WaterSensor> sensors;
  final int selectedFloor;
  final String? selectedSensorId;
  final bool isValveOpen;
  final ValueChanged<int> onSelectFloor;
  final ValueChanged<WaterSensor> onSelectSensor;

  @override
  State<House3DView> createState() => _House3DViewState();
}

class _House3DViewState extends State<House3DView>
    with SingleTickerProviderStateMixin {
  double _rotateX = -0.58;
  double _rotateY = 0.42;
  double _zoom = 1.0;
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
  void didUpdateWidget(covariant House3DView oldWidget) {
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

  void _resetView() {
    setState(() {
      _rotateX = -0.58;
      _rotateY = 0.42;
      _zoom = 1.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final sortedFloors = [...widget.floors]
      ..sort((a, b) => a.floorNumber.compareTo(b.floorNumber));

    return AspectRatio(
      aspectRatio: 16 / 10,
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF071225), Color(0xFF0D203F)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(
            color: AppColors.skyBlue.withValues(alpha: 0.35),
            width: 1.5,
          ),
          boxShadow: AppShadows.elevated,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.md - 1),
          child: Stack(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanUpdate: (details) {
                  setState(() {
                    _rotateY = (_rotateY + details.delta.dx * 0.008)
                        .clamp(-1.1, 1.1);
                    _rotateX = (_rotateX - details.delta.dy * 0.008)
                        .clamp(-1.05, -0.15);
                  });
                },
                child: Center(
                  child: AnimatedBuilder(
                    animation: _flowController,
                    builder: (context, _) {
                      return TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: _zoom),
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        builder: (context, animatedZoom, _) {
                          return Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.0012)
                              ..scaleByDouble(
                                animatedZoom,
                                animatedZoom,
                                1.0,
                                1.0,
                              )
                              ..rotateX(_rotateX)
                              ..rotateY(_rotateY),
                            child: SizedBox(
                              width: 340,
                              height: 240,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  for (final floor in sortedFloors)
                                    _Floor3DPlate(
                                      floor: floor,
                                      sensors: widget.sensors
                                          .where(
                                            (s) => s.floor == floor.floorNumber,
                                          )
                                          .toList(growable: false),
                                      isSelected: floor.floorNumber ==
                                          widget.selectedFloor,
                                      selectedSensorId: widget.selectedSensorId,
                                      flowProgress: widget.isValveOpen
                                          ? _flowController.value
                                          : null,
                                      onTapFloor: () => widget.onSelectFloor(
                                        floor.floorNumber,
                                      ),
                                      onTapSensor: widget.onSelectSensor,
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.navyDeep.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    border: Border.all(
                      color: AppColors.skyBlue.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.threed_rotation_rounded,
                        size: 14,
                        color: AppColors.skyBlue,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Drag to rotate • 3-Floor Isometric View',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.pureWhite,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.navyDeep.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.skyBlue.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Zoom out',
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          setState(() {
                            _zoom = math.max(0.65, _zoom - 0.15);
                          });
                        },
                        icon: const Icon(
                          Icons.zoom_out_rounded,
                          color: AppColors.pureWhite,
                          size: 18,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Zoom in',
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          setState(() {
                            _zoom = math.min(1.65, _zoom + 0.15);
                          });
                        },
                        icon: const Icon(
                          Icons.zoom_in_rounded,
                          color: AppColors.pureWhite,
                          size: 18,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Reset 3D view',
                        visualDensity: VisualDensity.compact,
                        onPressed: _resetView,
                        icon: const Icon(
                          Icons.refresh_rounded,
                          color: AppColors.skyBlue,
                          size: 18,
                        ),
                      ),
                    ],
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

class _Pipe3DFlowPainter extends CustomPainter {
  const _Pipe3DFlowPainter({
    required this.pipes,
    required this.flowProgress,
  });

  final List<PipeSegment> pipes;
  final double? flowProgress;

  @override
  void paint(Canvas canvas, Size size) {
    for (final pipe in pipes) {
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
        ..color = AppColors.skyBlue.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = pipe.isMainLine ? 2.6 : 1.6
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(path, pipePaint);

      if (flowProgress != null) {
        for (final metric in path.computeMetrics()) {
          final pos = metric.getTangentForOffset(
            metric.length * flowProgress!,
          );
          if (pos != null) {
            canvas.drawCircle(
              pos.position,
              3.2,
              Paint()..color = const Color(0xFF7DD3FC),
            );
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Pipe3DFlowPainter oldDelegate) {
    return oldDelegate.flowProgress != flowProgress;
  }
}

class _Floor3DPlate extends StatelessWidget {
  const _Floor3DPlate({
    required this.floor,
    required this.sensors,
    required this.isSelected,
    required this.selectedSensorId,
    required this.flowProgress,
    required this.onTapFloor,
    required this.onTapSensor,
  });

  final HouseFloor floor;
  final List<WaterSensor> sensors;
  final bool isSelected;
  final String? selectedSensorId;
  final double? flowProgress;
  final VoidCallback onTapFloor;
  final ValueChanged<WaterSensor> onTapSensor;

  @override
  Widget build(BuildContext context) {
    final verticalOffset =
        (2 - floor.floorNumber) * 62.0 + (isSelected ? -8.0 : 0.0);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      transform: Matrix4.translationValues(0, verticalOffset, 0),
      child: GestureDetector(
        onTap: onTapFloor,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          width: isSelected ? 314 : 294,
          height: isSelected ? 178 : 166,
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF132D54).withValues(alpha: 0.96)
                : const Color(0xFF0C1E3A).withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? AppColors.skyBlue
                  : AppColors.pureWhite.withValues(alpha: 0.22),
              width: isSelected ? 2.4 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: (isSelected ? AppColors.skyBlue : Colors.black)
                    .withValues(alpha: isSelected ? 0.38 : 0.45),
                blurRadius: isSelected ? 20 : 10,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              CustomPaint(
                size: Size(isSelected ? 314 : 294, isSelected ? 178 : 166),
                painter: _Pipe3DFlowPainter(
                  pipes: floor.pipes,
                  flowProgress: flowProgress,
                ),
              ),
              for (final room in floor.rooms)
                Positioned(
                  left: room.bounds.left * 300,
                  top: room.bounds.top * 170,
                  width: room.bounds.width * 300,
                  height: room.bounds.height * 170,
                  child: Container(
                    decoration: BoxDecoration(
                      color: room.isWetZone
                          ? AppColors.skyBlue.withValues(alpha: 0.14)
                          : Colors.transparent,
                      border: Border.all(
                        color: AppColors.pureWhite.withValues(alpha: 0.16),
                      ),
                    ),
                  ),
                ),
              for (final sensor in sensors)
                Positioned(
                  left: sensor.x * 300 - 10,
                  top: sensor.y * 170 - 10,
                  child: GestureDetector(
                    onTap: () => onTapSensor(sensor),
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: resolveSensorVisualStatus(sensor).color,
                        border: Border.all(
                          color: sensor.id == selectedSensorId
                              ? AppColors.pureWhite
                              : Colors.black26,
                          width: sensor.id == selectedSensorId ? 2 : 1,
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned(
                bottom: 6,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.royalBlue
                        : AppColors.navyDeep.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    floor.shortLabel,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.pureWhite,
                    ),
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

class _Pipe3DFlowPainter extends CustomPainter {
  const _Pipe3DFlowPainter({
    required this.pipes,
    required this.flowProgress,
  });

  final List<PipeSegment> pipes;
  final double? flowProgress;

  @override
  void paint(Canvas canvas, Size size) {
    for (final pipe in pipes) {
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
        ..color = AppColors.skyBlue.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = pipe.isMainLine ? 2.6 : 1.6
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(path, pipePaint);

      if (flowProgress != null) {
        for (final metric in path.computeMetrics()) {
          final pos = metric.getTangentForOffset(
            metric.length * flowProgress!,
          );
          if (pos != null) {
            canvas.drawCircle(
              pos.position,
              3.2,
              Paint()..color = const Color(0xFF7DD3FC),
            );
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Pipe3DFlowPainter oldDelegate) {
    return oldDelegate.flowProgress != flowProgress;
  }
}
