class Wallet {
  final String id;
  final String name;
  final double balance;
  final String? iconCode;
  final int? colorValue;
  final String? currencySymbol;
  final String? currencyCode;

  const Wallet({
    required this.id,
    required this.name,
    this.balance = 0.0,
    this.iconCode,
    this.colorValue,
    this.currencySymbol,
    this.currencyCode,
  });

  Wallet copyWith({
    String? id,
    String? name,
    double? balance,
    String? iconCode,
    int? colorValue,
    String? currencySymbol,
    String? currencyCode,
  }) {
    return Wallet(
      id: id ?? this.id,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      iconCode: iconCode ?? this.iconCode,
      colorValue: colorValue ?? this.colorValue,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      currencyCode: currencyCode ?? this.currencyCode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'balance': balance,
      'iconCode': iconCode,
      'colorValue': colorValue,
      'currencySymbol': currencySymbol,
      'currencyCode': currencyCode,
    };
  }

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      id: json['id'] as String,
      name: json['name'] as String,
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
      iconCode: json['iconCode'] as String?,
      colorValue: json['colorValue'] as int?,
      currencySymbol: json['currencySymbol'] as String?,
      currencyCode: json['currencyCode'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Wallet && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Wallet(id: $id, name: $name, balance: $balance)';
}
