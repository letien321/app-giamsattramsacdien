class PzemReading {
  final double u;     // voltage V
  final double i;     // current A
  final double p;     // power W
  final double e;     // energy kWh
  final double hz;    // frequency Hz
  final double pf;    // power factor
  final int ts;

  const PzemReading({
    required this.u,
    required this.i,
    required this.p,
    required this.e,
    required this.hz,
    required this.pf,
    required this.ts,
  });

  factory PzemReading.empty() => const PzemReading(
    u: 0, i: 0, p: 0, e: 0, hz: 0, pf: 0, ts: 0,
  );

  factory PzemReading.fromMap(Map<dynamic, dynamic>? m) {
    double _d(dynamic v) => (v is num) ? v.toDouble() : double.tryParse('$v') ?? 0.0;
    int _i(dynamic v) => (v is num) ? v.toInt() : int.tryParse('$v') ?? 0;

    if (m == null) return PzemReading.empty();
    return PzemReading(
      u: _d(m['u']),
      i: _d(m['i']),
      p: _d(m['p']),
      e: _d(m['e']),
      hz: _d(m['hz']),
      pf: _d(m['pf']),
      ts: _i(m['ts']),
    );
  }
}
