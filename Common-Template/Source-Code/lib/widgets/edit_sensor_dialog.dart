import 'package:flutter/material.dart';

import '../models/sensor.dart';
import '../services/leak_monitor_service.dart';
import '../theme/app_theme.dart';

class EditSensorDialog extends StatefulWidget {
  const EditSensorDialog({
    super.key,
    required this.service,
    required this.sensor,
  });

  final LeakMonitorService service;
  final WaterSensor sensor;

  @override
  State<EditSensorDialog> createState() => _EditSensorDialogState();
}

class _EditSensorDialogState extends State<EditSensorDialog> {
  late int _floor;
  late String _room;
  late double _x;
  late double _y;
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _floor = widget.sensor.floor;
    _room = widget.sensor.room;
    _x = widget.sensor.x;
    _y = widget.sensor.y;
    _nameController = TextEditingController(text: widget.sensor.name);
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
      _x = firstRoom.bounds.center.dx;
      _y = firstRoom.bounds.center.dy;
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
      _x = room.bounds.center.dx;
      _y = room.bounds.center.dy;
    });
  }

  @override
  Widget build(BuildContext context) {
    final rooms = widget.service.floorData(_floor).rooms;
    final roomExists = rooms.any((r) => r.name == _room);
    final selectedRoom = roomExists ? _room : rooms.first.name;

    return AlertDialog(
      title: Text('Edit ${widget.sensor.id}'),
      content: SizedBox(
        width: 420,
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
              initialValue: selectedRoom,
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
            const SizedBox(height: AppSpacing.md),
            Text(
              'Horizontal Position (${(_x * 100).round()}%)',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Slider(
              value: _x.clamp(0.06, 0.94),
              min: 0.06,
              max: 0.94,
              onChanged: (value) => setState(() => _x = value),
            ),
            Text(
              'Vertical Position (${(_y * 100).round()}%)',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Slider(
              value: _y.clamp(0.10, 0.90),
              min: 0.10,
              max: 0.90,
              onChanged: (value) => setState(() => _y = value),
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
            widget.service.updateSensor(
              sensorId: widget.sensor.id,
              name: _nameController.text,
              floor: _floor,
              room: selectedRoom,
              x: _x,
              y: _y,
            );
            Navigator.of(context).pop(true);
          },
          icon: const Icon(Icons.save_outlined, size: 18),
          label: const Text('Save Changes'),
        ),
      ],
    );
  }
}
