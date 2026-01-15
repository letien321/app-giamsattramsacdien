import 'package:flutter/material.dart';
import '../services/telemetry_service.dart';
import '../models/station_env.dart';
import 'port_detail_screen.dart';

class StationDetailScreen extends StatelessWidget {
  final int stationId;
  final VoidCallback onBack;

  const StationDetailScreen({
    super.key,
    required this.stationId,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                IconButton(onPressed: onBack, icon: const Icon(Icons.arrow_back)),
                const SizedBox(width: 8),
                Text("Trạm số $stationId",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: StreamBuilder<StationEnv>(
              stream: TelemetryService.instance.stationEnvStream(stationId),
              builder: (context, snap) {
                final env = snap.data ?? StationEnv.empty();
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _envItem("Nhiệt độ", "${env.temp.toStringAsFixed(1)} °C", Icons.thermostat),
                        _envItem("Độ ẩm", "${env.hum.toStringAsFixed(1)} %", Icons.water_drop),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(child: _portButton(context, title: "Cổng A", portKey: "A")),
                const SizedBox(width: 12),
                Expanded(child: _portButton(context, title: "Cổng B", portKey: "B")),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _envItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 22),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
            const SizedBox(height: 2),
            Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ],
        ),
      ],
    );
  }

  Widget _portButton(BuildContext context, {required String title, required String portKey}) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PortDetailScreen(stationId: stationId, portKey: portKey),
          ),
        );
      },
      child: Text(title),
    );
  }
}
