import 'package:decimal/decimal.dart';

/// Shared budget model for one category in one month.
/// [spent] is calculated from expense transactions (not stored).
class BudgetModel {
  const BudgetModel({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.limit,
    required this.spent,
    required this.month,
    required this.year,
    this.categoryIcon = 'more_horiz',
  });

  final String id;
  final String categoryId;
  final String categoryName;

  /// Icon identifier of the category (e.g. 'shopping_cart').
  final String categoryIcon;
  final Decimal limit;
  final Decimal spent;
  final int month;
  final int year;

  /// Budget Remaining = Budget Limit - Actual Expenses.
  Decimal get remaining => limit - spent;

  /// Budget Percentage = (Actual Expenses / Budget Limit) x 100.
  /// Display only. Returns 0 when the limit is zero.
  double get percent {
    if (limit.compareTo(Decimal.zero) <= 0) return 0;
    return spent.toDouble() / limit.toDouble() * 100;
  }

  bool get isExceeded => spent.compareTo(limit) > 0;

  factory BudgetModel.fromJson(
    Map<String, dynamic> json, {
    required Decimal spent,
  }) {
    final dynamic category = json['categories'];
    final Map<String, dynamic>? categoryMap =
        category is Map<String, dynamic> ? category : null;

    return BudgetModel(
      id: json['id'] as String,
      categoryId: json['category_id'] as String,
      categoryName: (categoryMap?['name'] as String?) ?? '',
      categoryIcon: (categoryMap?['icon'] as String?) ?? 'more_horiz',
      limit: Decimal.tryParse('${json['amount']}') ?? Decimal.zero,
      spent: spent,
      month: json['month'] as int,
      year: json['year'] as int,
    );
  }
}