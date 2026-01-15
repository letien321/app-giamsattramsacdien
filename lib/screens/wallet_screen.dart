import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../services/wallet_service.dart';

class WalletScreen extends StatelessWidget {
  final String userId;
  const WalletScreen({super.key, required this.userId});

  int _toInt(dynamic v) => (v is num) ? v.toInt() : int.tryParse('$v') ?? 0;
  double _toDouble(dynamic v) =>
      (v is num) ? v.toDouble() : double.tryParse('$v') ?? 0.0;

  @override
  Widget build(BuildContext context) {
    final ref = FirebaseDatabase.instance.ref('users/$userId');
    final topUpOptions = const [10000, 20000, 50000, 100000, 200000];

    return StreamBuilder<DatabaseEvent>(
      stream: ref.onValue,
      builder: (context, snap) {
        final m = (snap.data?.snapshot.value as Map?) ?? {};

        // ✅ FIX: không cast as int (Firebase hay trả num)
        final balance = _toInt(m['balance']);
        final debt = _toInt(m['debt']);

        return Scaffold(
          appBar: AppBar(title: const Text('Ví của tôi')),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _item('Số dư', '${_fmtMoney(balance)} đ'),

                // ✅ Bấm vào Nợ -> mở màn thanh toán
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => DebtPaymentScreen(userId: userId),
                      ),
                    );
                  },
                  child: _item(
                    'Nợ',
                    '${_fmtMoney(debt)} đ',
                    trailing: const Icon(Icons.chevron_right),
                  ),
                ),

                const SizedBox(height: 16),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Nạp tiền nhanh",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: topUpOptions.map((amt) {
                    return SizedBox(
                      width: 110,
                      height: 42,
                      child: OutlinedButton(
                        onPressed: () async {
                          await WalletService.instance.topUp(userId, amt);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Đã nạp ${_fmtMoney(amt)} đ')),
                          );
                        },
                        child: Text('+${_fmtMoney(amt)}'),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.add_card),
                    onPressed: () => _showCustomTopUp(context),
                    label: const Text('Nạp số khác'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _item(String t, String v, {Widget? trailing}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(t),
      trailing: trailing ?? Text(v, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: trailing != null ? Text(v, style: const TextStyle(fontWeight: FontWeight.bold)) : null,
    );
  }

  String _fmtMoney(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final idx = s.length - i;
      buf.write(s[i]);
      if (idx > 1 && idx % 3 == 1) buf.write('.');
    }
    return buf.toString();
  }

  Future<void> _showCustomTopUp(BuildContext context) async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Nạp số khác"),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: "Ví dụ: 75000"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Hủy")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Nạp")),
        ],
      ),
    );

    if (ok == true) {
      final amount = int.tryParse(ctrl.text.trim()) ?? 0;
      if (amount > 0) {
        await WalletService.instance.topUp(userId, amount);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đã nạp ${_fmtMoney(amount)} đ')),
        );
      }
    }
  }
}

/// ✅ Màn hình: bấm vào "Nợ" sẽ vào đây để thanh toán các phiên "debt"
class DebtPaymentScreen extends StatelessWidget {
  final String userId;
  const DebtPaymentScreen({super.key, required this.userId});

  int _toInt(dynamic v) => (v is num) ? v.toInt() : int.tryParse('$v') ?? 0;
  double _toDouble(dynamic v) =>
      (v is num) ? v.toDouble() : double.tryParse('$v') ?? 0.0;

  String _fmtMoney(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final idx = s.length - i;
      buf.write(s[i]);
      if (idx > 1 && idx % 3 == 1) buf.write('.');
    }
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    final sessionsRef = FirebaseDatabase.instance.ref('sessions');

    return Scaffold(
      appBar: AppBar(title: const Text("Thanh toán nợ")),
      body: StreamBuilder<DatabaseEvent>(
        stream: sessionsRef.orderByChild('userId').equalTo(userId).onValue,
        builder: (context, snap) {
          final data = (snap.data?.snapshot.value as Map?) ?? {};
          final sessions = <Map<String, dynamic>>[];

          data.forEach((k, v) {
            if (v is Map) {
              final m = v.cast<dynamic, dynamic>();
              final payStatus = (m['paymentStatus'] ?? '').toString();

              if (payStatus == 'debt') {
                sessions.add({
                  'id': k.toString(),
                  // ✅ FIX: parse số
                  'costVnd': _toInt(m['costVnd']),
                  'energyKwh': _toDouble(m['energyKwh']),
                  'stationId': m['stationId'] ?? '--',

                  // ✅ FIX: schema đang dùng là "port" + "stopTs"
                  'port': (m['port'] ?? '--').toString(),
                  'startTs': _toInt(m['startTs']),
                  'stopTs': _toInt(m['stopTs']),
                });
              }
            }
          });

          // ✅ FIX: sort theo stopTs (mới nhất trước)
          sessions.sort((a, b) => (b['stopTs'] as int).compareTo(a['stopTs'] as int));

          if (sessions.isEmpty) {
            return const Center(child: Text("Không có phiên nào đang nợ."));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: sessions.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final s = sessions[i];
              final cost = s['costVnd'] as int;
              final energy = s['energyKwh'] as double;

              return Card(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  title: Text(
                    "Trạm ${s['stationId']} • Cổng ${s['port']}",
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text("Điện năng: ${energy.toStringAsFixed(3)} kWh"),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("${_fmtMoney(cost)} đ",
                          style: const TextStyle(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 30,
                        child: ElevatedButton(
                          onPressed: () async {
                            try {
                              await WalletService.instance.paySession(
                                userId: userId,
                                sessionId: s['id'] as String,
                                cost: cost,
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Đã thanh toán!")),
                              );
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("$e")),
                              );
                            }
                          },
                          child: const Text("Trả"),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
