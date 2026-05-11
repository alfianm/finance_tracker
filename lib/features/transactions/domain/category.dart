enum CategoryType { income, expense }

class Category {
  final String id;
  final String name;
  final CategoryType type;
  final double? budgetLimit;
  final String? iconCode;
  final int? colorValue;

  const Category({
    required this.id,
    required this.name,
    required this.type,
    this.budgetLimit,
    this.iconCode,
    this.colorValue,
  });

  Category copyWith({
    String? id,
    String? name,
    CategoryType? type,
    double? budgetLimit,
    bool clearBudgetLimit = false,
    String? iconCode,
    int? colorValue,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      budgetLimit: clearBudgetLimit ? null : budgetLimit ?? this.budgetLimit,
      iconCode: iconCode ?? this.iconCode,
      colorValue: colorValue ?? this.colorValue,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'budgetLimit': budgetLimit,
      'iconCode': iconCode,
      'colorValue': colorValue,
    };
  }

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      type: CategoryType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => CategoryType.expense,
      ),
      budgetLimit: (json['budgetLimit'] as num?)?.toDouble(),
      iconCode: json['iconCode'] as String?,
      colorValue: json['colorValue'] as int?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Category(id: $id, name: $name, type: ${type.name})';
}
