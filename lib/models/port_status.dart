class PortStatus {
  final bool isCharging;
  final String? sessionId;
  final String? userId;
  final int? startTs;
  final int? stopTs;
  final String? fault;
  final int? ts;

  const PortStatus({
    required this.isCharging,
    this.sessionId,
    this.userId,
    this.startTs,
    this.stopTs,
    this.fault,
    this.ts,
  });

  factory PortStatus.empty() => const PortStatus(isCharging: false);

  factory PortStatus.fromMap(Map<dynamic, dynamic>? m) {
    if (m == null) return PortStatus.empty();

    bool _b(dynamic v) => v == true || v == 1 || '$v' == 'true';
    int? _i(dynamic v) => (v is num) ? v.toInt() : int.tryParse('$v');
    String? _s(dynamic v) {
      if (v == null) return null;
      final s = '$v'.trim();
      return s.isEmpty ? null : s;
    }

    return PortStatus(
      isCharging: _b(m['isCharging']),
      sessionId: _s(m['sessionId']),
      userId: _s(m['userId']),
      startTs: _i(m['startTs']),
      stopTs: _i(m['stopTs']),
      fault: _s(m['fault']),
      ts: _i(m['ts']),
    );
  }
}