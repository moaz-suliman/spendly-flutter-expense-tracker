import 'package:decimal/decimal.dart';

/// Numbers shown in the balance card and the two stat cards.
class HomeSummaryModel {
  const HomeSummaryModel({
    required this.totalIncome,
    required this.totalExpenses,
    required this.monthlyIncome,
    required this.monthlyExpenses,
  });

  final Decimal totalIncome;
  final Decimal totalExpenses;
  final Decimal monthlyIncome;
  final Decimal monthlyExpenses;

  /// Total Balance = Total Income - Total Expenses.
  Decimal get balance => totalIncome - totalExpenses;
}