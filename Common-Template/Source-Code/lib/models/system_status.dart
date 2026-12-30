enum ValveState {
  open,
  closed,
}

class SystemMetrics {
  const SystemMetrics({
    required this.totalSensors,
    required this.activeSensors,
    required this.detectedLeaks,
    required this.waterFlowLpm,
    required this.dailyUsageLiters,
    required this.pressureBar,
    required this.valveState,
    required this.autoShutoffEnabled,
  });

  final int totalSensors;
  final int activeSensors;
  final int detectedLeaks;
  final double waterFlowLpm;
  final double dailyUsageLiters;
  final double pressureBar;
  final ValveState valveState;
  final bool autoShutoffEnabled;
}
