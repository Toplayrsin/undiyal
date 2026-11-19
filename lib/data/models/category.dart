import 'transaction.dart';

class CategoryItem {
  final String id;
  final TransactionType type;
  final String name;
  final String icon; // Feather icon identifier
  final bool isDefault;

  const CategoryItem({
    required this.id,
    required this.type,
    required this.name,
    required this.icon,
    this.isDefault = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type.key,
        'name': name,
        'icon': icon,
        'isDefault': isDefault ? 1 : 0,
      };

  factory CategoryItem.fromMap(Map<String, dynamic> map) => CategoryItem(
        id: map['id'] as String,
        type: TransactionTypeExtension.fromString(map['type'] as String),
        name: map['name'] as String,
        icon: map['icon'] as String? ?? 'tag',
        isDefault: (map['isDefault'] as int?) == 1,
      );

  CategoryItem copyWith({
    String? id,
    TransactionType? type,
    String? name,
    String? icon,
    bool? isDefault,
  }) {
    return CategoryItem(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
