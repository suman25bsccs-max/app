import 'package:flutter/material.dart';

import '../models/sensor.dart';
import '../services/leak_monitor_service.dart';
import '../theme/app_theme.dart';

class AddSensorDialog extends StatefulWidget {
  const AddSensorDialog({
    super.key,
    required this.service,
    required this.initialFloor,
    this.initialPosition,
  });

  final LeakMonitorService service;
  final int initialFloor;
  final Offset? initialPosition;

  @override
  State<AddSensorDialog> createState() => _AddSensorDialogState();
}

class _AddSensorDialogState extends State<AddSensorDialog> {
  late int _floor;
  late String _room;
  late Offset _position;
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _floor = widget.initialFloor.clamp(1, 3);
    final floorData = widget.service.floorData(_floor);
    if (widget.initialPosition != null) {
      _position = widget.initialPosition!;
      _room = widget.service.roomForPoint(_floor, _position.dx, _position.dy);
    } else {
      final firstRoom = floorData.rooms.first;
      _room = firstRoom.name;
      _position = firstRoom.bounds.center;
    }
    _nameController = TextEditingController(text: '$_room Sensor');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _onFloorChanged(int floor) {
    final floorData = widget.service.floorData(floor);
    final firstRoom = floorData.rooms.first;
    setState(() {
      _floor = floor;
      _room = firstRoom.name;
      _position = firstRoom.bounds.center;
      _nameController.text = '$_room Sensor';
    });
  }

  void _onRoomChanged(String roomName) {
    final floorData = widget.service.floorData(_floor);
    final room = floorData.rooms.firstWhere(
      (r) => r.name == roomName,
      orElse: () => floorData.rooms.first,
    );
    setState(() {
      _room = room.name;
      _position = room.bounds.center;
      _nameController.text = '${room.name} Sensor';
    });
  }

  @override
  Widget build(BuildContext context) {
    final rooms = widget.service.floorData(_floor).rooms;

    return AlertDialog(
      title: const Text('Add Water Sensor'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Sensor Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<int>(
              initialValue: _floor,
              decoration: const InputDecoration(
                labelText: 'Floor',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 1, child: Text('1st Floor • Ground')),
                DropdownMenuItem(value: 2, child: Text('2nd Floor • Living')),
                DropdownMenuItem(value: 3, child: Text('3rd Floor • Attic')),
              ],
              onChanged: (value) {
                if (value != null) _onFloorChanged(value);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: _room,
              decoration: const InputDecoration(
                labelText: 'Room',
                border: OutlineInputBorder(),
              ),
              items: rooms
                  .map(
                    (r) => DropdownMenuItem(
                      value: r.name,
                      child: Text(r.name),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) _onRoomChanged(value);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Placement coordinates: (${(_position.dx * 100).round()}%, ${(_position.dy * 100).round()}%)',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: () {
            final created = widget.service.addSensor(
              name: _nameController.text,
              floor: _floor,
              room: _room,
              x: _position.dx,
              y: _position.dy,
            );
            Navigator.of(context).pop<WaterSensor>(created);
          },
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Place Sensor'),
        ),
      ],
    );
  }
}
