import 'package:firebase_database/firebase_database.dart';

class WalletService {
  WalletService._();
  static final instance = WalletService._();

  final _db = FirebaseDatabase.instance.ref();

  Future<Map<String, int>> getWallet(String userId) async {
    final snap = await _db.child('users/$userId').get();
    final m = (snap.value as Map?)?.cast<dynamic, dynamic>();
    int toInt(dynamic v) => (v is num) ? v.toInt() : int.tryParse('$v') ?? 0;

    return {
      'balance': toInt(m?['balance']),
      'debt': toInt(m?['debt']),
    };
  }

  /// Nạp tiền: tự động trả nợ trước, phần còn lại vào số dư
  Future<void> topUp(String userId, int amount) async {
    final w = await getWallet(userId);
    int balance = w['balance']!;
    int debt = w['debt']!;

    if (amount <= 0) return;

    // trả nợ trước
    if (debt > 0) {
      final pay = amount >= debt ? debt : amount;
      debt -= pay;
      amount -= pay;
    }

    // còn lại cộng vào số dư
    balance += amount;

    await _db.update({
      'users/$userId/balance': balance,
      'users/$userId/debt': debt,
    });
  }

  /// Thanh toán 1 phiên sạc:
  /// - Nếu đủ tiền: trừ balance
  /// - Nếu không đủ: phần thiếu sẽ chuyển thành debt
  /// - Rule: debt KHÔNG được vượt quá balance hiện tại (ý bạn: nợ không quá số dư)
  Future<void> paySession({
    required String userId,
    required String sessionId,
    required int cost,
  }) async {
    final w = await getWallet(userId);
    int balance = w['balance']!;
    int debt = w['debt']!;

    if (cost <= 0) {
      await _db.update({
        'sessions/$sessionId/paymentStatus': 'paid',
      });
      return;
    }

    if (balance >= cost) {
      balance -= cost;

      await _db.update({
        'users/$userId/balance': balance,
        'users/$userId/debt': debt,
        'sessions/$sessionId/paymentStatus': 'paid',
      });
      return;
    }

    // thiếu tiền -> tạo nợ
    final int thieu = cost - balance;

    // rule: nợ không vượt quá số dư hiện tại
    // (lúc này balance là số dư hiện có, nhưng sắp về 0 nếu tạo nợ)
    // Ý bạn: nếu thiếu quá lớn thì bắt nạp thêm và không cho sạc/thanh toán
    if (thieu > balance) {
      throw Exception('Không đủ số dư, vui lòng nạp thêm');
    }

    debt += thieu;
    balance = 0;

    await _db.update({
      'users/$userId/balance': balance,
      'users/$userId/debt': debt,
      'sessions/$sessionId/paymentStatus': 'debt',
    });
  }
}
