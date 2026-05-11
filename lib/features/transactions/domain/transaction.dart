enum TransactionType { income, expense, transfer }

class Transaction {
  final String id;
  final TransactionType type;
  final double amount;
  final DateTime date;
  final String walletId;
  final String? categoryId;
  final String? targetWalletId;
  final String? notes;

  const Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    required this.walletId,
    this.categoryId,
    this.targetWalletId,
    this.notes,
  });

  Transaction copyWith({
    String? id,
    TransactionType? type,
    double? amount,
    DateTime? date,
    String? walletId,
    String? categoryId,
    String? targetWalletId,
    String? notes,
  }) {
    return Transaction(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      walletId: walletId ?? this.walletId,
      categoryId: categoryId ?? this.categoryId,
      targetWalletId: targetWalletId ?? this.targetWalletId,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'amount': amount,
      'date': date.toIso8601String(),
      'walletId': walletId,
      'categoryId': categoryId,
      'targetWalletId': targetWalletId,
      'notes': notes,
    };
  }

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      type: TransactionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => TransactionType.expense,
      ),
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      walletId: json['walletId'] as String,
      categoryId: json['categoryId'] as String?,
      targetWalletId: json['targetWalletId'] as String?,
      notes: json['notes'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Transaction &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'Transaction(id: $id, type: ${type.name}, amount: $amount)';
}
