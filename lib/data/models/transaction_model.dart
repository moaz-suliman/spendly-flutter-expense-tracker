import 'package:decimal/decimal.dart';

/// Shared transaction model. Maps the `transactions` table
/// (the category name and icon come from the embedded category).
class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.title,
    required this.amount,
    required this.isIncome,
    required this.date,
    this.categoryIcon = 'more_horiz',
    this.description,
  });

  final String id;
  final String categoryId;
  final String categoryName;

  /// Icon identifier of the category (e.g. 'shopping_cart').
  final String categoryIcon;
  final String title;

  /// Always positive. [isIncome] decides the sign.
  final Decimal amount;
  final bool isIncome;
  final DateTime date;

  /// Optional notes.
  final String? description;

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final dynamic category = json['categories'];
    final Map<String, dynamic>? categoryMap =
        category is Map<String, dynamic> ? category : null;

    return TransactionModel(
      id: json['id'] as String,
      categoryId: json['category_id'] as String,
      categoryName: (categoryMap?['name'] as String?) ?? '',
      categoryIcon: (categoryMap?['icon'] as String?) ?? 'more_horiz',
      title: (json['title'] as String?) ?? '',
      amount: _parseAmount(json['amount']),
      isIncome: json['type'] == 'income',
      date: DateTime.parse(json['transaction_date'] as String),
      description: json['description'] as String?,
    );
  }

  static Decimal _parseAmount(dynamic value) {
    if (value is num || value is String) {
      return Decimal.tryParse(value.toString()) ?? Decimal.zero;
    }
    return Decimal.zero;
  }
}