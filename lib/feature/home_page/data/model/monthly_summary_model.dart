import 'package:decimal/decimal.dart';

/// Income and expenses of one month, used by the Spending Overview chart.
class MonthlySummaryModel {
  const MonthlySummaryModel({
    required this.monthLabel,
    required this.income,
    required this.expenses,
  });

  final String monthLabel;
  final Decimal income;
  final Decimal expenses;
}