export 'category.dart';

enum TransactionType {
  income,
  expense,
}

extension TransactionTypeExtension on TransactionType {
  String get key => this == TransactionType.income ? 'income' : 'expense';

  static TransactionType fromString(String val) =>
      val == 'income' ? TransactionType.income : TransactionType.expense;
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
        categoryId: map['categoryId'] as String? ?? 'general',
        categoryName: map['categoryName'] as String? ?? 'General',
        categoryIcon: map['categoryIcon'] as String? ?? 'tag',
        title: map['title'] as String,
        amount: (map['amount'] as num).toDouble(),
        date: map['date'] as String,
        notes: map['notes'] as String?,
      );
}
