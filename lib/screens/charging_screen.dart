import 'package:flutter/material.dart';
import '../models/charging_data.dart';

class ChargingScreen extends StatelessWidget {
  final ChargingData chargingData;
  final VoidCallback onStopCharging;

  const ChargingScreen({
    super.key,
    required this.chargingData,
    required this.onStopCharging,
  });

  String _fmt2(int n) => n.toString().padLeft(2, "0");

  String _fmtDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    return "${_fmt2(h)}:${_fmt2(m)}:${_fmt2(s)}";
  }

  @override
  Widget build(BuildContext context) {
    final percent = chargingData.batteryPercent.clamp(0, 100);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          const Text(
            "Đang sạc",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),

          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: const Color(0xFFECFDF5),
                        ),
                        child: const Icon(Icons.bolt, color: Color(0xFF16A34A)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          "Trạm ${chargingData.stationId} • Cổng ${chargingData.portKey}",
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: percent / 100.0,
                      minHeight: 10,
                      backgroundColor: const Color(0xFFE5E7EB),
                      valueColor: const AlwaysStoppedAnimation(Color(0xFF16A34A)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Pin: $percent% • Còn khoảng: ${chargingData.estimatedTimeLeft}",
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(child: _metric("Thời gian", _fmtDuration(chargingData.duration))),
              const SizedBox(width: 10),
              Expanded(child: _metric("Điện năng", "${chargingData.energyKwh.toStringAsFixed(1)} kWh")),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _metric("Công suất", "${chargingData.powerW} W")),
              const SizedBox(width: 10),
              Expanded(child: _metric("Tiền tạm tính", "${chargingData.currentCostVnd} đ")),
            ],
          ),

          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: onStopCharging,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: const Text(
                "Dừng sạc",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metric(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}
