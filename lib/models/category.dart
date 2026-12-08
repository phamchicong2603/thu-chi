enum CategoryType { income, expense }

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.type,
    this.icon = 'category',
    this.isDefault = false,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final CategoryType type;
  final String icon;
  final bool isDefault;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Category copyWith({
    String? id,
    String? name,
    CategoryType? type,
    String? icon,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'type': type.name,
        'icon': icon,
        'isDefault': isDefault,
        'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
        'updatedAt': (updatedAt ?? DateTime.now()).toIso8601String(),
      };

  factory Category.fromMap(String id, Map<String, dynamic> map) {
    final typeName = map['type'] as String? ?? 'expense';
    return Category(
      id: id,
      name: map['name'] as String? ?? 'Khác',
      type: typeName == 'income' ? CategoryType.income : CategoryType.expense,
      icon: map['icon'] as String? ?? 'category',
      isDefault: map['isDefault'] as bool? ?? false,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? ''),
      updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? ''),
    );
  }
}
