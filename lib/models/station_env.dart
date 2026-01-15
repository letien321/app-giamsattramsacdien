class StationEnv {
  final double temp;
  final double hum;
  final int ts;

  const StationEnv({
    required this.temp,
    required this.hum,
    required this.ts,
  });

  factory StationEnv.empty() => const StationEnv(temp: 0, hum: 0, ts: 0);

  factory StationEnv.fromMap(Map<dynamic, dynamic>? m) {
    double _d(dynamic v) => (v is num) ? v.toDouble() : double.tryParse('$v') ?? 0.0;
    int _i(dynamic v) => (v is num) ? v.toInt() : int.tryParse('$v') ?? 0;

    if (m == null) return StationEnv.empty();
    return StationEnv(
      temp: _d(m['temp']),
      hum: _d(m['hum']),
      ts: _i(m['ts']),
    );
  }
}
