class WalletModel {
  final String id;
  final String name;
  final double balance;
  final double initialBalance;
  final String icon;
  final int colorValue;
  final bool isDefault;
  final DateTime createdAt;

  WalletModel({
    required this.id,
    required this.name,
    required this.balance,
    required this.initialBalance,
    required this.icon,
    required this.colorValue,
    this.isDefault = false,
    required this.createdAt,
  });

  WalletModel copyWith({
    String? id,
    String? name,
    double? balance,
    double? initialBalance,
    String? icon,
    int? colorValue,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return WalletModel(
      id: id ?? this.id,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      initialBalance: initialBalance ?? this.initialBalance,
      icon: icon ?? this.icon,
      colorValue: colorValue ?? this.colorValue,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'balance': balance,
      'initialBalance': initialBalance,
      'icon': icon,
      'colorValue': colorValue,
      'isDefault': isDefault ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory WalletModel.fromMap(Map<String, dynamic> map) {
    return WalletModel(
      id: map['id'] as String,
      name: map['name'] as String,
      balance: (map['balance'] as num).toDouble(),
      initialBalance: (map['initialBalance'] as num?)?.toDouble() ?? (map['balance'] as num).toDouble(),
      icon: map['icon'] as String,
      colorValue: map['colorValue'] as int,
      isDefault: (map['isDefault'] as int?) == 1,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}

