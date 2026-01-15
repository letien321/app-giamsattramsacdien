import 'package:flutter/material.dart';

import '../models/pzem_reading.dart';
import '../models/port_status.dart';
import '../services/telemetry_service.dart';
import '../services/command_service.dart';

class PortDetailScreen extends StatelessWidget {
  final int stationId;
  final String portKey;

  const PortDetailScreen({
    super.key,
    required this.stationId,
    required this.portKey,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Trạm $stationId - Cổng $portKey')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: StreamBuilder<PortStatus>(
          stream: TelemetryService.instance.portStatusStream(stationId, portKey),
          builder: (context, statusSnap) {
            final st = statusSnap.data ?? PortStatus.empty();
            final canStop = st.isCharging && (st.sessionId?.trim().isNotEmpty ?? false);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StreamBuilder<PzemReading>(
                  stream: TelemetryService.instance.portPzemStream(stationId, portKey),
                  builder: (context, snap) {
                    final r = snap.data;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Dữ liệu PZEM',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 12),
                            _row('Điện áp (U)', '${r?.u.toStringAsFixed(1) ?? '--'} V'),
                            _row('Dòng (I)', '${r?.i.toStringAsFixed(2) ?? '--'} A'),
                            _row('Công suất (P)', '${r?.p.toStringAsFixed(0) ?? '--'} W'),
                            _row('Điện năng', '${r?.e.toStringAsFixed(3) ?? '--'} kWh'),
                            const SizedBox(height: 10),
                            _row('Trạng thái', st.isCharging ? 'Đang sạc' : 'Đang rảnh'),
                            _row('Session', st.sessionId ?? '--'),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const Spacer(),
                if (canStop) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDC2626),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      onPressed: () async {
                        await CommandService.instance.requestStop(
                          stationId: stationId,
                          portKey: portKey,
                          sessionId: st.sessionId!.trim(),
                        );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Đã gửi lệnh DỪNG xuống trạm")),
                        );
                      },
                      child: const Text(
                        "Dừng sạc",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _row(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: const TextStyle(color: Colors.black54)),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
