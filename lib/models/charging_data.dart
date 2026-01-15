class ChargingData {
  final int stationId;
  final String portKey; // "A" | "B"
  final DateTime startTime;
  final Duration duration;
  final int batteryPercent;
  final double energyKwh;
  final int currentCostVnd;
  final int powerW;
  final String estimatedTimeLeft;
  final String? sessionId;

  const ChargingData({
    required this.stationId,
    required this.portKey,
    required this.startTime,
    required this.duration,
    required this.batteryPercent,
    required this.energyKwh,
    required this.currentCostVnd,
    required this.powerW,
    required this.estimatedTimeLeft,
    this.sessionId,
  });

  ChargingData copyWith({
    int? stationId,
    String? portKey,
    DateTime? startTime,
    Duration? duration,
    int? batteryPercent,
    double? energyKwh,
    int? currentCostVnd,
    int? powerW,
    String? estimatedTimeLeft,
    String? sessionId,
  }) {
    return ChargingData(
      stationId: stationId ?? this.stationId,
      portKey: portKey ?? this.portKey,
      startTime: startTime ?? this.startTime,
      duration: duration ?? this.duration,
      batteryPercent: batteryPercent ?? this.batteryPercent,
      energyKwh: energyKwh ?? this.energyKwh,
      currentCostVnd: currentCostVnd ?? this.currentCostVnd,
      powerW: powerW ?? this.powerW,
      estimatedTimeLeft: estimatedTimeLeft ?? this.estimatedTimeLeft,
      sessionId: sessionId ?? this.sessionId,
    );
  }

  static ChargingData initial() => ChargingData(
    stationId: 1,
    portKey: "A",
    startTime: DateTime.now(),
    duration: Duration.zero,
    batteryPercent: 0,
    energyKwh: 0.0,
    currentCostVnd: 0,
    powerW: 0,
    estimatedTimeLeft: "-- phút",
    sessionId: null,
  );
}
