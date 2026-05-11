import 'transaction.dart';

enum RecurringFrequency { daily, weekly, monthly, yearly }

class RecurringTransaction {
  final String id;
  final TransactionType type;
  final double amount;
  final String walletId;
  final String? categoryId;
  final String? targetWalletId;
  final String? notes;
  final RecurringFrequency frequency;
  final DateTime startDate;
  final DateTime nextExecutionDate;
  final bool isActive;

  const RecurringTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.walletId,
    this.categoryId,
    this.targetWalletId,
    this.notes,
    required this.frequency,
    required this.startDate,
    required this.nextExecutionDate,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'amount': amount,
      'walletId': walletId,
      'categoryId': categoryId,
      'targetWalletId': targetWalletId,
      'notes': notes,
      'frequency': frequency.name,
      'startDate': startDate.toIso8601String(),
      'nextExecutionDate': nextExecutionDate.toIso8601String(),
      'isActive': isActive ? 1 : 0,
    };
  }

  factory RecurringTransaction.fromJson(Map<String, dynamic> json) {
    return RecurringTransaction(
      id: json['id'] as String,
      type: TransactionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => TransactionType.expense,
      ),
      amount: (json['amount'] as num).toDouble(),
      walletId: json['walletId'] as String,
      categoryId: json['categoryId'] as String?,
      targetWalletId: json['targetWalletId'] as String?,
      notes: json['notes'] as String?,
      frequency: RecurringFrequency.values.firstWhere(
        (e) => e.name == json['frequency'],
        orElse: () => RecurringFrequency.monthly,
      ),
      startDate: DateTime.parse(json['startDate'] as String),
      nextExecutionDate: DateTime.parse(json['nextExecutionDate'] as String),
      isActive: (json['isActive'] as int) == 1,
    );
  }

  RecurringTransaction copyWith({
    String? id,
    TransactionType? type,
    double? amount,
    String? walletId,
    String? categoryId,
    String? targetWalletId,
    String? notes,
    RecurringFrequency? frequency,
    DateTime? startDate,
    DateTime? nextExecutionDate,
    bool? isActive,
  }) {
    return RecurringTransaction(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      walletId: walletId ?? this.walletId,
      categoryId: categoryId ?? this.categoryId,
      targetWalletId: targetWalletId ?? this.targetWalletId,
      notes: notes ?? this.notes,
      frequency: frequency ?? this.frequency,
      startDate: startDate ?? this.startDate,
      nextExecutionDate: nextExecutionDate ?? this.nextExecutionDate,
      isActive: isActive ?? this.isActive,
    );
  }
}
