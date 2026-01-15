import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  String _fmtTs(dynamic ts) {
    final int? ms = (ts is num) ? ts.toInt() : int.tryParse('$ts');
    if (ms == null || ms == 0) return '--';
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
  }

  int _toInt(dynamic v) => (v is num) ? v.toInt() : int.tryParse('$v') ?? 0;
  double _toDouble(dynamic v) => (v is num) ? v.toDouble() : double.tryParse('$v') ?? 0.0;

  @override
  Widget build(BuildContext context) {
    final ref = FirebaseDatabase.instance.ref('sessions');

    return SafeArea(
      child: StreamBuilder<DatabaseEvent>(
        stream: ref.onValue,
        builder: (context, snap) {
          final raw = (snap.data?.snapshot.value as Map?) ?? {};

          final items = <Map<String, dynamic>>[];

          raw.forEach((sid, v) {
            if (v is Map) {
              final m = v.cast<dynamic, dynamic>();

              final startTs = _toInt(m['startTs']);
              final stopTs = _toInt(m['stopTs']); // ESP: stopTs
              final bestTs = stopTs != 0 ? stopTs : startTs;

              items.add({
                'sessionId': sid.toString(),
                'stationId': m['stationId'] ?? '--',
                'portKey': (m['port'] ?? '--').toString(),
                'userId': (m['userId'] ?? '--').toString(),
                'energyKwh': _toDouble(m['energyKwh']),
                'costVnd': _toInt(m['costVnd']),
                'startTs': startTs,
                'stopTs': stopTs,
                'bestTs': bestTs,
                'status': (stopTs == 0) ? 'active' : 'done',
                'reason': (m['reason'] ?? '').toString(),
              });
            }
          });

          if (items.isEmpty) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              children: const [
                Text("Lịch sử", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                SizedBox(height: 12),
                Text("Chưa có phiên sạc nào."),
              ],
            );
          }

          // mới nhất trước
          items.sort((a, b) => (b['bestTs'] as int).compareTo(a['bestTs'] as int));
          final latest = items.first;

          final stationId = latest['stationId'];
          final portKey = latest['portKey'];
          final energy = (latest['energyKwh'] as double);
          final cost = (latest['costVnd'] as int);
          final status = latest['status'].toString();

          final subtitle =
              'Trạm $stationId • Cổng $portKey • ${energy.toStringAsFixed(3)} kWh\n'
              'UID: ${latest['userId']}\n'
              'Bắt đầu: ${_fmtTs(latest['startTs'])} • Kết thúc: ${_fmtTs(latest['stopTs'])}\n'
              'Lý do: ${(latest['reason'] as String).isEmpty ? "--" : latest['reason']}';

          final badge = _badge(status);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              const Text("Lịch sử", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),

              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                child: ListTile(
                  tileColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  title: Row(
                    children: [
                      const Expanded(
                        child: Text("Phiên mới nhất", style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          color: badge.$2,
                        ),
                        child: Text(
                          badge.$1,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  subtitle: Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey.shade600, height: 1.35),
                  ),
                  trailing: Text("$cost đ", style: const TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  (String, Color) _badge(String status) {
    if (status == 'active') return ('Đang sạc', const Color(0xFFFEF3C7));
    if (status == 'done') return ('Hoàn tất', const Color(0xFFE0E7FF));
    return (status, const Color(0xFFF3F4F6));
  }
}
