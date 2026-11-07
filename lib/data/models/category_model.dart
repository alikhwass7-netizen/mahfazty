class CategoryModel {
  final String id;
  final String name;
  final String type; // 'expense' or 'income'
  final String icon;
  final int colorValue;
  final bool isDefault;

  CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.colorValue,
    this.isDefault = false,
  });

  CategoryModel copyWith({
    String? id,
    String? name,
    String? type,
    String? icon,
    int? colorValue,
    bool? isDefault,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      colorValue: colorValue ?? this.colorValue,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'icon': icon,
      'colorValue': colorValue,
      'isDefault': isDefault ? 1 : 0,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as String,
      name: map['name'] as String,
      type: map['type'] as String,
      icon: map['icon'] as String,
      colorValue: map['colorValue'] as int,
      isDefault: (map['isDefault'] as int?) == 1,
    );
  }
}

