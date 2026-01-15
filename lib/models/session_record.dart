class SessionRecord {
  final int stationId;
  final String port; // 'A'|'B'
  final String userId; // UID RFID
  final int startTs;
  final int stopTs;
  final double energyKwh;
  final int costVnd;
  final String? reason;
  final int? updatedTs;

  const SessionRecord({
    required this.stationId,
    required this.port,
    required this.userId,
    required this.startTs,
    required this.stopTs,
    required this.energyKwh,
    required this.costVnd,
    this.reason,
    this.updatedTs,
  });

  factory SessionRecord.empty() => const SessionRecord(
    stationId: 0,
    port: '--',
    userId: '',
    startTs: 0,
    stopTs: 0,
    energyKwh: 0,
    costVnd: 0,
    reason: null,
    updatedTs: null,
  );

  factory SessionRecord.fromMap(Map<dynamic, dynamic>? m) {
    if (m == null) return SessionRecord.empty();
    double _d(dynamic v) => (v is num) ? v.toDouble() : double.tryParse('$v') ?? 0.0;
    int _i(dynamic v) => (v is num) ? v.toInt() : int.tryParse('$v') ?? 0;
    String _s(dynamic v, [String def = '']) => (v == null) ? def : '$v';

    return SessionRecord(
      stationId: _i(m['stationId']),
      port: _s(m['port'], '--'),
      userId: _s(m['userId'], ''),
      startTs: _i(m['startTs']),
      stopTs: _i(m['stopTs']),
      energyKwh: _d(m['energyKwh']),
      costVnd: _i(m['costVnd']),
      reason: m['reason'] == null ? null : '${m['reason']}',
      updatedTs: m['updatedTs'] == null ? null : _i(m['updatedTs']),
    );
  }
}
