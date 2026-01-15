import 'package:flutter/material.dart';
import '../models/charging_data.dart';

class HomeScreen extends StatelessWidget {
  final bool isCharging;
  final ChargingData? chargingData;
  final void Function(int stationId) onOpenStation;

  const HomeScreen({
    super.key,
    required this.isCharging,
    required this.onOpenStation,
    this.chargingData,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          const Text(
            "Trang chủ",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Text(
            "Chọn trạm để xem 2 cổng sạc (A/B)",
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 14),

          _stationCard(1),
          const SizedBox(height: 12),
          _stationCard(2),

          const SizedBox(height: 14),
          if (isCharging && chargingData != null)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE5E7EB)),
                color: Colors.white,
              ),
              child: Row(
                children: [
                  const Icon(Icons.bolt, color: Color(0xFF16A34A)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Đang sạc: Trạm ${chargingData!.stationId} • Cổng ${chargingData!.portKey} • ${chargingData!.batteryPercent}%",
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _stationCard(int id) {
    final isThisStationCharging =
        isCharging && chargingData != null && chargingData!.stationId == id;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => onOpenStation(id),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE5E7EB)),
          color: Colors.white,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: const Color(0xFFECFDF5),
              ),
              child: const Icon(Icons.ev_station, color: Color(0xFF16A34A)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Trạm sạc #$id",
                      style: const TextStyle(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 2),
                  Text(
                    isThisStationCharging
                        ? "Đang sạc • Cổng ${chargingData!.portKey}"
                        : "2 cổng • A, B",
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
