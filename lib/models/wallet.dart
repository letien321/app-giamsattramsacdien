class Wallet {
  final int balance;
  final int debt;

  const Wallet({
    required this.balance,
    required this.debt,
  });

  factory Wallet.empty() => const Wallet(balance: 0, debt: 0);

  factory Wallet.fromMap(Map<dynamic, dynamic>? m) {
    if (m == null) return Wallet.empty();
    return Wallet(
      balance: (m['balance'] ?? 0) as int,
      debt: (m['debt'] ?? 0) as int,
    );
  }
}
