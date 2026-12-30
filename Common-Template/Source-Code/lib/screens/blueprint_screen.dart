import 'package:flutter/material.dart';

import '../models/sensor.dart';
import '../models/system_status.dart';
import '../services/leak_monitor_service.dart';
import '../theme/app_theme.dart';
import '../widgets/add_sensor_dialog.dart';
import '../widgets/blueprint_canvas.dart';
import '../widgets/edit_sensor_dialog.dart';
import '../widgets/house_3d_view.dart';
import '../widgets/premium_card.dart';
import '../widgets/sensor_actions.dart';
import '../widgets/sensor_details_dialog.dart';
import '../widgets/sensor_status_helper.dart';

class BlueprintScreen extends StatefulWidget {
  const BlueprintScreen({
    super.key,
    required this.service,
  });

  final LeakMonitorService service;

  @override
  State<BlueprintScreen> createState() => _BlueprintScreenState();
}

class _BlueprintScreenState extends State<BlueprintScreen> {
  String? _selectedSensorId;
  bool _isPlacementMode = false;
  bool _is3DView = false;

  Future<void> _openAddSensorDialog({Offset? position}) async {
    final created = await showDialog<WaterSensor>(
      context: context,
      builder: (_) => AddSensorDialog(
        service: widget.service,
        initialFloor: widget.service.selectedFloor,
        initialPosition: position,
      ),
    );
    if (created != null && mounted) {
      widget.service.selectFloor(created.floor);
      setState(() {
        _selectedSensorId = created.id;
        _isPlacementMode = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final floors = LeakMonitorService.houseFloors;
    final selectedFloorNumber = widget.service.selectedFloor;
    final currentFloor = floors.firstWhere(
      (f) => f.floorNumber == selectedFloorNumber,
      orElse: () => floors.first,
    );
    final floorSensors = widget.service.sensorsForFloor(selectedFloorNumber);

    final selectedSensor = floorSensors.cast<WaterSensor?>().firstWhere(
          (s) => s?.id == _selectedSensorId,
          orElse: () => floorSensors.isNotEmpty ? floorSensors.first : null,
        );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PremiumCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 700;
                return Flex(
                  direction: isCompact ? Axis.vertical : Axis.horizontal,
                  crossAxisAlignment: isCompact
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentFloor.name,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          currentFloor.subtitle,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    if (isCompact)
                      const SizedBox(height: AppSpacing.md)
                    else
                      const Spacer(),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ...floors.map((floor) {
                          final isActive =
                              floor.floorNumber == selectedFloorNumber;
                          final leakCount =
                              widget.service.leaksOnFloor(floor.floorNumber);
                          return _FloorSwitchButton(
                            label: floor.shortLabel,
                            isSelected: isActive,
                            leakCount: leakCount,
                            onTap: () {
                              widget.service.selectFloor(floor.floorNumber);
                              setState(() => _selectedSensorId = null);
                            },
                          );
                        }),
                        FilledButton.icon(
                          onPressed: () {
                            setState(() {
                              _is3DView = !_is3DView;
                              if (_is3DView) _isPlacementMode = false;
                            });
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: _is3DView
                                ? AppColors.skyBlue
                                : AppColors.navySurface,
                          ),
                          icon: Icon(
                            _is3DView
                                ? Icons.grid_view_rounded
                                : Icons.view_in_ar_rounded,
                            size: 18,
                          ),
                          label: Text(_is3DView ? '2D Blueprint' : '3D House View'),
                        ),
                        if (!_is3DView)
                          FilledButton.icon(
                            onPressed: () {
                              setState(
                                () => _isPlacementMode = !_isPlacementMode,
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: _isPlacementMode
                                  ? AppColors.emerald
                                  : AppColors.navyDark,
                            ),
                            icon: Icon(
                              _isPlacementMode
                                  ? Icons.close_rounded
                                  : Icons.add_location_alt_rounded,
                              size: 18,
                            ),
                            label: Text(
                              _isPlacementMode
                                  ? 'Cancel Placement'
                                  : 'Place Sensor',
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 960;

              final blueprintArea = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_is3DView)
                    House3DView(
                      floors: floors,
                      sensors: widget.service.sensors,
                      selectedFloor: selectedFloorNumber,
                      selectedSensorId: selectedSensor?.id,
                      isValveOpen:
                          widget.service.valveState == ValveState.open,
                      onSelectFloor: (floor) {
                        widget.service.selectFloor(floor);
                        setState(() => _selectedSensorId = null);
                      },
                      onSelectSensor: (sensor) {
                        widget.service.selectFloor(sensor.floor);
                        setState(() => _selectedSensorId = sensor.id);
                      },
                    )
                  else
                    BlueprintCanvas(
                      floor: currentFloor,
                      sensors: floorSensors,
                      selectedSensorId: selectedSensor?.id,
                      isPlacementMode: _isPlacementMode,
                      isValveOpen:
                          widget.service.valveState == ValveState.open,
                      onTapBlueprint: (pos) =>
                          _openAddSensorDialog(position: pos),
                      onSelectSensor: (sensor) {
                        setState(() => _selectedSensorId = sensor.id);
                      },
                    ),
                  const SizedBox(height: AppSpacing.sm),
                  const Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.xs,
                    children: [
                      _LegendItem(
                        color: AppColors.skyBlue,
                        label: 'Water Pipe',
                      ),
                      _LegendItem(
                        color: AppColors.emerald,
                        label: 'Normal',
                      ),
                      _LegendItem(
                        color: AppColors.crimson,
                        label: 'Leakage',
                      ),
                      _LegendItem(
                        color: Color(0xFFEAB308),
                        label: 'Low Battery',
                      ),
                      _LegendItem(
                        color: AppColors.mutedSlate,
                        label: 'Offline',
                      ),
                    ],
                  ),
                ],
              );

              final inspectorPanel = selectedSensor == null
                  ? const PremiumCard(
                      child: Text('No sensors installed on this floor.'),
                    )
                  : _SensorInspectorCard(
                      sensor: selectedSensor,
                      onToggleLeak: () =>
                          widget.service.toggleSensorLeak(selectedSensor.id),
                      onEdit: () async {
                        final saved = await showDialog<bool>(
                          context: context,
                          builder: (_) => EditSensorDialog(
                            service: widget.service,
                            sensor: selectedSensor,
                          ),
                        );
                        if (saved == true && mounted) {
                          final updated = widget.service.sensors.firstWhere(
                            (s) => s.id == selectedSensor.id,
                            orElse: () => selectedSensor,
                          );
                          widget.service.selectFloor(updated.floor);
                        }
                      },
                      onRemove: () async {
                        final removed = await confirmAndRemoveSensor(
                          context: context,
                          service: widget.service,
                          sensor: selectedSensor,
                        );
                        if (removed && mounted) {
                          setState(() => _selectedSensorId = null);
                        }
                      },
                    );

              if (!isWide) {
                return Column(
                  children: [
                    blueprintArea,
                    const SizedBox(height: AppSpacing.md),
                    inspectorPanel,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 7, child: blueprintArea),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(flex: 3, child: inspectorPanel),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FloorSwitchButton extends StatelessWidget {
  const _FloorSwitchButton({
    required this.label,
    required this.isSelected,
    required this.leakCount,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final int leakCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.royalBlue : AppColors.iceBackground,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppColors.royalBlue : AppColors.borderLight,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? AppColors.pureWhite : AppColors.slateText,
                ),
              ),
              if (leakCount > 0) ...[
                const SizedBox(width: 6),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.pureWhite : AppColors.crimson,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _SensorInspectorCard extends StatelessWidget {
  const _SensorInspectorCard({
    required this.sensor,
    required this.onToggleLeak,
    required this.onEdit,
    required this.onRemove,
  });

  final WaterSensor sensor;
  final VoidCallback onToggleLeak;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final badge = buildSensorStatusBadge(sensor);

    return PremiumCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  sensor.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              badge,
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${sensor.id} • ${sensor.room} • Floor ${sensor.floor}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(),
          const SizedBox(height: AppSpacing.md),
          _InspectorRow(
            label: 'Sensor ID',
            value: sensor.id,
          ),
          const SizedBox(height: AppSpacing.sm),
          _InspectorRow(
            label: 'Location',
            value: 'Floor ${sensor.floor} • ${sensor.room}',
          ),
          const SizedBox(height: AppSpacing.sm),
          _InspectorRow(
            label: 'Connection',
            value: sensor.isOnline ? 'Online' : 'Offline',
          ),
          const SizedBox(height: AppSpacing.sm),
          _InspectorRow(
            label: 'Leakage Status',
            value: sensor.hasLeak
                ? 'Leak (${sensor.moistureLevel}%)'
                : 'Dry (${sensor.moistureLevel}%)',
          ),
          const SizedBox(height: AppSpacing.sm),
          _InspectorRow(
            label: 'Flow Rate',
            value: '${sensor.flowRateLpm} L/min',
          ),
          const SizedBox(height: AppSpacing.sm),
          _InspectorRow(
            label: 'Battery Health',
            value: '${sensor.batteryPercent}%',
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => showSensorDetailsDialog(
                context: context,
                sensor: sensor,
              ),
              icon: const Icon(Icons.open_in_new_rounded, size: 16),
              label: const Text('Full Details'),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed:
                  sensor.status == SensorStatus.offline ? null : onToggleLeak,
              style: FilledButton.styleFrom(
                backgroundColor:
                    sensor.hasLeak ? AppColors.emerald : AppColors.royalBlue,
              ),
              icon: Icon(
                sensor.hasLeak
                    ? Icons.check_circle_outline_rounded
                    : Icons.bug_report_outlined,
                size: 18,
              ),
              label: Text(
                sensor.hasLeak ? 'Clear Leak Alert' : 'Simulate Leak',
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onRemove,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.crimson,
                    side: BorderSide(
                      color: AppColors.crimson.withValues(alpha: 0.4),
                    ),
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('Remove'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InspectorRow extends StatelessWidget {
  const _InspectorRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(value, style: Theme.of(context).textTheme.titleSmall),
      ],
    );
  }
}
