enum TransactionType {
  income,
  expense,
}

extension TransactionTypeExtension on TransactionType {
  String get key => this == TransactionType.income ? 'income' : 'expense';

  static TransactionType fromString(String val) =>
      val == 'income' ? TransactionType.income : TransactionType.expense;
}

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
        icon: map['icon'] as String,
        isDefault: (map['isDefault'] as int?) == 1,
      );
}

class Transaction {
  final String id;
  final TransactionType type;
  final String categoryId;
  final String categoryName;
  final String categoryIcon;
  final String title;
  final double amount;
  final String date; // YYYY-MM-DD
  final String? notes;

  const Transaction({
    required this.id,
    required this.type,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
    required this.title,
    required this.amount,
    required this.date,
    this.notes,
  });

  Transaction copyWith({
    String? id,
    TransactionType? type,
    String? categoryId,
    String? categoryName,
    String? categoryIcon,
    String? title,
    double? amount,
    String? date,
    String? notes,
  }) {
    return Transaction(
      id: id ?? this.id,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type.key,
        'categoryId': categoryId,
        'categoryName': categoryName,
        'categoryIcon': categoryIcon,
        'title': title,
        'amount': amount,
        'date': date,
        'notes': notes,
      };

  factory Transaction.fromMap(Map<String, dynamic> map) => Transaction(
        id: map['id'] as String,
        type: TransactionTypeExtension.fromString(map['type'] as String),
        categoryId: map['categoryId'] as String,
        categoryName: map['categoryName'] as String,
        categoryIcon: map['categoryIcon'] as String,
        title: map['title'] as String,
        amount: (map['amount'] as num).toDouble(),
        date: map['date'] as String,
        notes: map['notes'] as String?,
      );
}
