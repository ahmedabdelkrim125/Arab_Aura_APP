class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.paymentMethod,
    required this.description,
    required this.status,
    required this.createdAt,
  });

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      amount: (json['amount'] as num?) ?? 0,
      paymentMethod: (json['paymentMethod'] ?? '').toString(),
      description: (json['description'] ?? json['reference'] ?? '').toString(),
      status: (json['status'] ?? 'completed').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()),
    );
  }

  final String id;
  final String type;
  final num amount;
  final String paymentMethod;
  final String description;
  final String status;
  final DateTime? createdAt;
}

class WalletSummary {
  const WalletSummary({required this.balance, required this.transactions});

  factory WalletSummary.fromJson(Map<String, dynamic> json) {
    final rawTx = json['transactions'];
    final txs = rawTx is List
        ? rawTx
              .whereType<Map<String, dynamic>>()
              .map(WalletTransaction.fromJson)
              .toList()
        : const <WalletTransaction>[];

    return WalletSummary(
      balance: (json['balance'] as num?) ?? 0,
      transactions: txs,
    );
  }

  final num balance;
  final List<WalletTransaction> transactions;
}
