import 'package:decimal/decimal.dart';

/// One month on the Monthly Trend line chart.
class TrendPointModel {
  const TrendPointModel({
    required this.label,
    required this.income,
    required this.expenses,
  });

  final String label;
  final Decimal income;
  final Decimal expenses;
}