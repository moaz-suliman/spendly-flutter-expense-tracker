import 'package:decimal/decimal.dart';

/// Total spent in one expense category during the selected month.
class CategorySpendingModel {
  const CategorySpendingModel({
    required this.categoryName,
    required this.amount,
    this.categoryIcon = 'more_horiz',
  });

  final String categoryName;

  /// Icon identifier of the category (e.g. 'shopping_cart').
  final String categoryIcon;
  final Decimal amount;
}