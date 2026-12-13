import 'package:decimal/decimal.dart';
import 'package:spendly/feature/analytics/data/model/category_spending_model.dart';

/// Income and per-category spending for one month.
class AnalyticsMonthData {
  const AnalyticsMonthData({required this.income, required this.categories});

  final Decimal income;
  final List<CategorySpendingModel> categories;

  /// Total expenses = sum of all category totals.
  Decimal get expenses => categories.fold(
        Decimal.zero,
        (Decimal sum, CategorySpendingModel c) => sum + c.amount,
      );

  /// Net Savings = Total Income - Total Expenses.
  Decimal get netSavings => income - expenses;

  /// Categories ordered from the highest spending to the lowest.
  List<CategorySpendingModel> get sortedCategories {
    final List<CategorySpendingModel> sorted = [...categories];
    sorted.sort(
      (CategorySpendingModel a, CategorySpendingModel b) =>
          b.amount.compareTo(a.amount),
    );
    return sorted;
  }
}