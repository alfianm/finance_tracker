enum DebtType { debt, loan } // debt: kita hutang, loan: orang hutang kita

class Debt {
  final String id;
  final String personName;
  final double amount;
  final DebtType type;
  final DateTime? dueDate;
  final String? notes;
  final bool isPaid;
  final DateTime createdAt;

  const Debt({
    required this.id,
    required this.personName,
    required this.amount,
    required this.type,
    this.dueDate,
    this.notes,
    this.isPaid = false,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'personName': personName,
      'amount': amount,
      'type': type.name,
      'dueDate': dueDate?.toIso8601String(),
      'notes': notes,
      'isPaid': isPaid ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Debt.fromJson(Map<String, dynamic> json) {
    return Debt(
      id: json['id'] as String,
      personName: json['personName'] as String,
      amount: (json['amount'] as num).toDouble(),
      type: DebtType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => DebtType.debt,
      ),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate'] as String) : null,
      notes: json['notes'] as String?,
      isPaid: (json['isPaid'] as int) == 1,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Debt copyWith({
    String? id,
    String? personName,
    double? amount,
    DebtType? type,
    DateTime? dueDate,
    String? notes,
    bool? isPaid,
    DateTime? createdAt,
  }) {
    return Debt(
      id: id ?? this.id,
      personName: personName ?? this.personName,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      dueDate: dueDate ?? this.dueDate,
      notes: notes ?? this.notes,
      isPaid: isPaid ?? this.isPaid,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
