import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/app_notification.dart';
import '../models/floor_plan.dart';
import '../models/sensor.dart';
import '../models/system_status.dart';
import '../models/water_alert.dart';
import 'local_storage_service.dart';

class LeakMonitorService extends ChangeNotifier {
  LeakMonitorService({LocalStorageService? storage})
      : _storage = storage ?? LocalStorageService() {
    _initData();
    _syncInitialNotifications();
    _loadPersistedState();
  }

  final LocalStorageService _storage;
  final List<WaterSensor> _sensors = [];
  final List<WaterAlert> _alerts = [];
  final List<AppNotification> _notifications = [];
  final StreamController<AppNotification> _notificationStream =
      StreamController<AppNotification>.broadcast();
  ValveState _valveState = ValveState.open;
  bool _autoShutoffEnabled = true;
  bool _autoShutoffTriggered = false;
  bool _pushNotificationsEnabled = true;
  bool _soundAlarmEnabled = true;
  bool _isDarkMode = false;
  int _selectedFloor = 1;

  List<WaterSensor> get sensors => List.unmodifiable(_sensors);
  List<WaterAlert> get alerts => List.unmodifiable(_alerts);
  List<WaterAlert> get activeAlerts =>
      _alerts.where((a) => !a.isResolved).toList(growable: false);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.isRead).length;
  Stream<AppNotification> get onNewNotification => _notificationStream.stream;
  ValveState get valveState => _valveState;
  bool get autoShutoffEnabled => _autoShutoffEnabled;
  bool get autoShutoffTriggered => _autoShutoffTriggered;
  bool get pushNotificationsEnabled => _pushNotificationsEnabled;
  bool get soundAlarmEnabled => _soundAlarmEnabled;
  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  int get selectedFloor => _selectedFloor;

  SystemMetrics get metrics {
    final total = _sensors.length;
    final active = _sensors.where((s) => s.isOnline).length;
    final leaks = _sensors.where((s) => s.hasLeak).length;
    final flow = _valveState == ValveState.closed
        ? 0.0
        : _sensors.fold<double>(0.0, (sum, s) => sum + s.flowRateLpm);

    return SystemMetrics(
      totalSensors: total,
      activeSensors: active,
      detectedLeaks: leaks,
      waterFlowLpm: double.parse(flow.toStringAsFixed(1)),
      dailyUsageLiters: 312.4,
      pressureBar: _valveState == ValveState.closed ? 0.0 : 3.4,
      valveState: _valveState,
      autoShutoffEnabled: _autoShutoffEnabled,
    );
  }

  List<WaterSensor> sensorsForFloor(int floor) =>
      _sensors.where((s) => s.floor == floor).toList(growable: false);

  int leaksOnFloor(int floor) =>
      _sensors.where((s) => s.floor == floor && s.hasLeak).length;

  void selectFloor(int floor) {
    if (floor < 1 || floor > 3 || floor == _selectedFloor) return;
    _selectedFloor = floor;
    notifyListeners();
  }

  HouseFloor floorData(int floor) {
    return houseFloors.firstWhere(
      (f) => f.floorNumber == floor,
      orElse: () => houseFloors.first,
    );
  }

  String roomForPoint(int floor, double x, double y) {
    final floorInfo = floorData(floor);
    final point = Offset(x, y);
    for (final room in floorInfo.rooms) {
      if (room.bounds.contains(point)) {
        return room.name;
      }
    }
    return floorInfo.rooms.first.name;
  }

  WaterSensor addSensor({
    required String name,
    required int floor,
    required String room,
    required double x,
    required double y,
  }) {
    final clampedFloor = floor.clamp(1, 3);
    final floorCount = _sensors.where((s) => s.floor == clampedFloor).length + 1;
    var candidateId = 'SN-$clampedFloor${floorCount.toString().padLeft(2, '0')}';
    var suffix = floorCount;
    while (_sensors.any((s) => s.id == candidateId)) {
      suffix++;
      candidateId = 'SN-$clampedFloor${suffix.toString().padLeft(2, '0')}';
    }

    final sensor = WaterSensor(
      id: candidateId,
      name: name.trim().isEmpty ? '$room Node' : name.trim(),
      floor: clampedFloor,
      room: room,
      x: x.clamp(0.06, 0.94),
      y: y.clamp(0.10, 0.90),
      status: SensorStatus.active,
      moistureLevel: 12,
      flowRateLpm: 0.4,
      batteryPercent: 100,
      lastUpdated: DateTime.now(),
    );

    _sensors.add(sensor);
    notifyListeners();
    _persistState();
    return sensor;
  }

  void removeSensor(String sensorId) {
    final before = _sensors.length;
    _sensors.removeWhere((s) => s.id == sensorId);
    if (_sensors.length == before) return;
    _alerts.removeWhere((a) => a.sensorId == sensorId);
    notifyListeners();
    _persistState();
  }

  void updateSensor({
    required String sensorId,
    required String name,
    required int floor,
    required String room,
    required double x,
    required double y,
  }) {
    final idx = _sensors.indexWhere((s) => s.id == sensorId);
    if (idx == -1) return;

    final clampedFloor = floor.clamp(1, 3);
    final current = _sensors[idx];
    _sensors[idx] = current.copyWith(
      name: name.trim().isEmpty ? current.name : name.trim(),
      floor: clampedFloor,
      room: room,
      x: x.clamp(0.06, 0.94),
      y: y.clamp(0.10, 0.90),
      lastUpdated: DateTime.now(),
    );
    notifyListeners();
    _persistState();
  }

  void toggleValve() {
    setValveOpen(_valveState == ValveState.closed);
  }

  void setValveOpen(bool isOpen) {
    _valveState = isOpen ? ValveState.open : ValveState.closed;
    if (isOpen) {
      _autoShutoffTriggered = false;
    }
    notifyListeners();
    _persistState();
  }

  void setAutoShutoff(bool enabled) {
    _autoShutoffEnabled = enabled;
    notifyListeners();
    _persistState();
  }

  void setPushNotifications(bool enabled) {
    _pushNotificationsEnabled = enabled;
    notifyListeners();
    _persistState();
  }

  void setSoundAlarm(bool enabled) {
    _soundAlarmEnabled = enabled;
    notifyListeners();
    _persistState();
  }

  void setDarkMode(bool enabled) {
    if (_isDarkMode == enabled) return;
    _isDarkMode = enabled;
    notifyListeners();
    _persistState();
  }

  Future<void> resetDemoData() async {
    _sensors.clear();
    _alerts.clear();
    _notifications.clear();
    _valveState = ValveState.open;
    _autoShutoffEnabled = true;
    _autoShutoffTriggered = false;
    _pushNotificationsEnabled = true;
    _soundAlarmEnabled = true;
    _initData();
    _syncInitialNotifications();
    notifyListeners();
    await _persistState();
  }

  Future<void> _loadPersistedState() async {
    final data = await _storage.readState();
    if (data.isEmpty) return;

    var changed = false;

    final savedDark = data['isDarkMode'];
    if (savedDark is bool && savedDark != _isDarkMode) {
      _isDarkMode = savedDark;
      changed = true;
    }

    final savedAutoShutoff = data['autoShutoffEnabled'];
    if (savedAutoShutoff is bool) {
      _autoShutoffEnabled = savedAutoShutoff;
      changed = true;
    }

    final savedPush = data['pushNotificationsEnabled'];
    if (savedPush is bool) {
      _pushNotificationsEnabled = savedPush;
      changed = true;
    }

    final savedSound = data['soundAlarmEnabled'];
    if (savedSound is bool) {
      _soundAlarmEnabled = savedSound;
      changed = true;
    }

    final savedValve = data['valveOpen'];
    if (savedValve is bool) {
      _valveState = savedValve ? ValveState.open : ValveState.closed;
      changed = true;
    }

    final savedSensors = data['sensors'];
    if (savedSensors is List && savedSensors.isNotEmpty) {
      final parsed = savedSensors
          .whereType<Map<String, dynamic>>()
          .map(WaterSensor.fromJson)
          .toList();
      if (parsed.isNotEmpty) {
        _sensors
          ..clear()
          ..addAll(parsed);
        _notifications.clear();
        _syncInitialNotifications();
        changed = true;
      }
    }

    if (changed) {
      notifyListeners();
    }
  }

  Future<void> _persistState() async {
    await _storage.writeState({
      'isDarkMode': _isDarkMode,
      'autoShutoffEnabled': _autoShutoffEnabled,
      'pushNotificationsEnabled': _pushNotificationsEnabled,
      'soundAlarmEnabled': _soundAlarmEnabled,
      'valveOpen': _valveState == ValveState.open,
      'sensors': _sensors.map((s) => s.toJson()).toList(growable: false),
    });
  }

  void toggleSensorLeak(String sensorId) {
    final idx = _sensors.indexWhere((s) => s.id == sensorId);
    if (idx == -1) return;

    final current = _sensors[idx];
    final now = DateTime.now();

    if (current.hasLeak) {
      _sensors[idx] = current.copyWith(
        status: SensorStatus.active,
        moistureLevel: 14,
        flowRateLpm: 0.4,
        lastUpdated: now,
      );
      for (var i = 0; i < _alerts.length; i++) {
        if (_alerts[i].sensorId == sensorId && !_alerts[i].isResolved) {
          _alerts[i] = _alerts[i].copyWith(isResolved: true);
        }
      }
    } else {
      _sensors[idx] = current.copyWith(
        status: SensorStatus.leakDetected,
        moistureLevel: 92,
        flowRateLpm: 6.8,
        lastUpdated: now,
      );
      _alerts.insert(
        0,
        WaterAlert(
          id: 'ALT-${now.millisecondsSinceEpoch}',
          sensorId: current.id,
          sensorName: current.name,
          title: 'Active Leak Detected',
          location: '${current.room} • Floor ${current.floor}',
          floor: current.floor,
          timestamp: now,
          severity: AlertSeverity.critical,
          flowRateLpm: 6.8,
        ),
      );
      if (_autoShutoffEnabled) {
        _valveState = ValveState.closed;
        _autoShutoffTriggered = true;
      }
      _emitNotification(
        sensorId: current.id,
        title: 'Leak Detected: ${current.name}',
        message:
            '${current.room} (Floor ${current.floor}) • Flow 6.8 L/min',
        category: NotificationCategory.leak,
      );
    }

    notifyListeners();
  }

  void markNotificationRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx == -1 || _notifications[idx].isRead) return;
    _notifications[idx] = _notifications[idx].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (var i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    notifyListeners();
  }

  void _emitNotification({
    required String sensorId,
    required String title,
    required String message,
    required NotificationCategory category,
    bool broadcast = true,
  }) {
    final notification = AppNotification(
      id: 'NTF-${DateTime.now().microsecondsSinceEpoch}',
      sensorId: sensorId,
      title: title,
      message: message,
      category: category,
      timestamp: DateTime.now(),
    );
    _notifications.insert(0, notification);
    if (broadcast && _pushNotificationsEnabled) {
      _notificationStream.add(notification);
    }
  }

  void _syncInitialNotifications() {
    for (final sensor in _sensors) {
      if (sensor.hasLeak) {
        _emitNotification(
          sensorId: sensor.id,
          title: 'Leak Detected: ${sensor.name}',
          message: '${sensor.room} • Floor ${sensor.floor}',
          category: NotificationCategory.leak,
          broadcast: false,
        );
      } else if (sensor.status == SensorStatus.offline) {
        _emitNotification(
          sensorId: sensor.id,
          title: 'Sensor Offline: ${sensor.name}',
          message: '${sensor.room} • Floor ${sensor.floor}',
          category: NotificationCategory.offline,
          broadcast: false,
        );
      } else if (sensor.batteryPercent <= 20) {
        _emitNotification(
          sensorId: sensor.id,
          title: 'Low Battery (${sensor.batteryPercent}%): ${sensor.name}',
          message: '${sensor.room} • Floor ${sensor.floor}',
          category: NotificationCategory.lowBattery,
          broadcast: false,
        );
      }
    }
  }

  @override
  void dispose() {
    _notificationStream.close();
    super.dispose();
  }

  void resolveAlert(String alertId) {
    final alertIndex = _alerts.indexWhere((a) => a.id == alertId);
    if (alertIndex == -1) return;

    final alert = _alerts[alertIndex];
    _alerts[alertIndex] = alert.copyWith(isResolved: true);

    final sensorIndex = _sensors.indexWhere((s) => s.id == alert.sensorId);
    if (sensorIndex != -1 && _sensors[sensorIndex].hasLeak) {
      _sensors[sensorIndex] = _sensors[sensorIndex].copyWith(
        status: SensorStatus.active,
        moistureLevel: 15,
        flowRateLpm: 0.3,
        lastUpdated: DateTime.now(),
      );
    }
    notifyListeners();
  }

  void clearResolvedAlerts() {
    _alerts.removeWhere((a) => a.isResolved);
    notifyListeners();
  }

  static const List<HouseFloor> houseFloors = [
    HouseFloor(
      floorNumber: 1,
      name: '1st Floor • Ground Level',
      shortLabel: '1st Floor',
      subtitle: 'Main Intake, Kitchen & Utility Zones',
      rooms: [
        FloorRoom(
          name: 'Kitchen',
          bounds: Rect.fromLTWH(0.05, 0.08, 0.42, 0.40),
          isWetZone: true,
        ),
        FloorRoom(
          name: 'Living Room',
          bounds: Rect.fromLTWH(0.49, 0.08, 0.46, 0.52),
        ),
        FloorRoom(
          name: 'Utility & Valve',
          bounds: Rect.fromLTWH(0.05, 0.50, 0.42, 0.42),
          isWetZone: true,
        ),
        FloorRoom(
          name: 'Powder Room',
          bounds: Rect.fromLTWH(0.49, 0.62, 0.24, 0.30),
          isWetZone: true,
        ),
        FloorRoom(
          name: 'Garage Entry',
          bounds: Rect.fromLTWH(0.75, 0.62, 0.20, 0.30),
        ),
      ],
      pipes: [
        PipeSegment(
          isMainLine: true,
          points: [
            Offset(0.12, 0.92),
            Offset(0.12, 0.68),
            Offset(0.28, 0.68),
            Offset(0.28, 0.24),
          ],
        ),
        PipeSegment(
          points: [
            Offset(0.28, 0.68),
            Offset(0.60, 0.68),
            Offset(0.60, 0.76),
          ],
        ),
      ],
    ),
    HouseFloor(
      floorNumber: 2,
      name: '2nd Floor • Living Quarters',
      shortLabel: '2nd Floor',
      subtitle: 'Master Bath, Guest Bath & Laundry',
      rooms: [
        FloorRoom(
          name: 'Master Bath',
          bounds: Rect.fromLTWH(0.05, 0.08, 0.38, 0.44),
          isWetZone: true,
        ),
        FloorRoom(
          name: 'Master Suite',
          bounds: Rect.fromLTWH(0.45, 0.08, 0.50, 0.44),
        ),
        FloorRoom(
          name: 'Laundry',
          bounds: Rect.fromLTWH(0.05, 0.54, 0.30, 0.38),
          isWetZone: true,
        ),
        FloorRoom(
          name: 'Guest Bath',
          bounds: Rect.fromLTWH(0.37, 0.54, 0.28, 0.38),
          isWetZone: true,
        ),
        FloorRoom(
          name: 'Bedroom 2',
          bounds: Rect.fromLTWH(0.67, 0.54, 0.28, 0.38),
        ),
      ],
      pipes: [
        PipeSegment(
          isMainLine: true,
          points: [
            Offset(0.22, 0.92),
            Offset(0.22, 0.26),
            Offset(0.34, 0.26),
          ],
        ),
        PipeSegment(
          points: [
            Offset(0.22, 0.68),
            Offset(0.50, 0.68),
            Offset(0.50, 0.78),
          ],
        ),
      ],
    ),
    HouseFloor(
      floorNumber: 3,
      name: '3rd Floor • Attic & Roofline',
      shortLabel: '3rd Floor',
      subtitle: 'Water Heater, Roof Tank & Attic Bath',
      rooms: [
        FloorRoom(
          name: 'Roof Tank & Heater',
          bounds: Rect.fromLTWH(0.05, 0.08, 0.45, 0.44),
          isWetZone: true,
        ),
        FloorRoom(
          name: 'Attic Studio',
          bounds: Rect.fromLTWH(0.52, 0.08, 0.43, 0.52),
        ),
        FloorRoom(
          name: 'Attic Bath',
          bounds: Rect.fromLTWH(0.05, 0.54, 0.45, 0.38),
          isWetZone: true,
        ),
        FloorRoom(
          name: 'HVAC & Drainage',
          bounds: Rect.fromLTWH(0.52, 0.62, 0.43, 0.30),
          isWetZone: true,
        ),
      ],
      pipes: [
        PipeSegment(
          isMainLine: true,
          points: [
            Offset(0.24, 0.28),
            Offset(0.24, 0.74),
            Offset(0.36, 0.74),
          ],
        ),
        PipeSegment(
          points: [
            Offset(0.24, 0.48),
            Offset(0.72, 0.48),
            Offset(0.72, 0.76),
          ],
        ),
      ],
    ),
  ];

  void _initData() {
    final now = DateTime.now();
    _sensors.addAll([
      WaterSensor(
        id: 'SN-101',
        name: 'Kitchen Sink Node',
        floor: 1,
        room: 'Kitchen',
        x: 0.26,
        y: 0.24,
        status: SensorStatus.active,
        moistureLevel: 12,
        flowRateLpm: 1.8,
        batteryPercent: 94,
        lastUpdated: now.subtract(const Duration(minutes: 2)),
      ),
      WaterSensor(
        id: 'SN-102',
        name: 'Dishwasher Line',
        floor: 1,
        room: 'Kitchen',
        x: 0.36,
        y: 0.36,
        status: SensorStatus.active,
        moistureLevel: 15,
        flowRateLpm: 0.6,
        batteryPercent: 88,
        lastUpdated: now.subtract(const Duration(minutes: 4)),
      ),
      WaterSensor(
        id: 'SN-103',
        name: 'Main Valve Flow',
        floor: 1,
        room: 'Utility & Valve',
        x: 0.16,
        y: 0.72,
        status: SensorStatus.active,
        moistureLevel: 10,
        flowRateLpm: 3.2,
        batteryPercent: 100,
        lastUpdated: now.subtract(const Duration(minutes: 1)),
      ),
      WaterSensor(
        id: 'SN-104',
        name: 'Powder Room Basin',
        floor: 1,
        room: 'Powder Room',
        x: 0.60,
        y: 0.76,
        status: SensorStatus.active,
        moistureLevel: 18,
        flowRateLpm: 0.2,
        batteryPercent: 91,
        lastUpdated: now.subtract(const Duration(minutes: 5)),
      ),
      WaterSensor(
        id: 'SN-201',
        name: 'Master Shower Drain',
        floor: 2,
        room: 'Master Bath',
        x: 0.22,
        y: 0.24,
        status: SensorStatus.active,
        moistureLevel: 21,
        flowRateLpm: 1.4,
        batteryPercent: 86,
        lastUpdated: now.subtract(const Duration(minutes: 3)),
      ),
      WaterSensor(
        id: 'SN-202',
        name: 'Washing Machine',
        floor: 2,
        room: 'Laundry',
        x: 0.20,
        y: 0.72,
        status: SensorStatus.leakDetected,
        moistureLevel: 89,
        flowRateLpm: 4.5,
        batteryPercent: 79,
        lastUpdated: now.subtract(const Duration(minutes: 1)),
      ),
      WaterSensor(
        id: 'SN-203',
        name: 'Guest Vanity Pipe',
        floor: 2,
        room: 'Guest Bath',
        x: 0.50,
        y: 0.75,
        status: SensorStatus.active,
        moistureLevel: 14,
        flowRateLpm: 0.3,
        batteryPercent: 92,
        lastUpdated: now.subtract(const Duration(minutes: 6)),
      ),
      WaterSensor(
        id: 'SN-204',
        name: 'Master Tub Valve',
        floor: 2,
        room: 'Master Bath',
        x: 0.34,
        y: 0.38,
        status: SensorStatus.offline,
        moistureLevel: 0,
        flowRateLpm: 0.0,
        batteryPercent: 12,
        lastUpdated: now.subtract(const Duration(hours: 3)),
      ),
      WaterSensor(
        id: 'SN-301',
        name: 'Water Heater Tank',
        floor: 3,
        room: 'Roof Tank & Heater',
        x: 0.24,
        y: 0.28,
        status: SensorStatus.active,
        moistureLevel: 16,
        flowRateLpm: 1.1,
        batteryPercent: 97,
        lastUpdated: now.subtract(const Duration(minutes: 2)),
      ),
      WaterSensor(
        id: 'SN-302',
        name: 'Attic Bath Trap',
        floor: 3,
        room: 'Attic Bath',
        x: 0.28,
        y: 0.74,
        status: SensorStatus.active,
        moistureLevel: 13,
        flowRateLpm: 0.2,
        batteryPercent: 90,
        lastUpdated: now.subtract(const Duration(minutes: 7)),
      ),
      WaterSensor(
        id: 'SN-303',
        name: 'HVAC Condensate Pan',
        floor: 3,
        room: 'HVAC & Drainage',
        x: 0.72,
        y: 0.76,
        status: SensorStatus.active,
        moistureLevel: 19,
        flowRateLpm: 0.4,
        batteryPercent: 16,
        lastUpdated: now.subtract(const Duration(minutes: 4)),
      ),
    ]);

    _alerts.addAll([
      WaterAlert(
        id: 'ALT-1001',
        sensorId: 'SN-202',
        sensorName: 'Washing Machine',
        title: 'Moisture Spike at Washing Machine',
        location: 'Laundry • Floor 2',
        floor: 2,
        timestamp: now.subtract(const Duration(minutes: 4)),
        severity: AlertSeverity.critical,
        flowRateLpm: 4.5,
      ),
      WaterAlert(
        id: 'ALT-1002',
        sensorId: 'SN-204',
        sensorName: 'Master Tub Valve',
        title: 'Sensor Offline (Low Battery)',
        location: 'Master Bath • Floor 2',
        floor: 2,
        timestamp: now.subtract(const Duration(hours: 2)),
        severity: AlertSeverity.warning,
        flowRateLpm: 0.0,
      ),
      WaterAlert(
        id: 'ALT-1003',
        sensorId: 'SN-101',
        sensorName: 'Kitchen Sink Node',
        title: 'Routine Pressure Check Passed',
        location: 'Kitchen • Floor 1',
        floor: 1,
        timestamp: now.subtract(const Duration(hours: 6)),
        severity: AlertSeverity.info,
        flowRateLpm: 1.8,
        isResolved: true,
      ),
    ]);
  }
}
