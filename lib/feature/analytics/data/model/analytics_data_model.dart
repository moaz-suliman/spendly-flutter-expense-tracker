import 'package:decimal/decimal.dart';
import 'package:spendly/feature/analytics/data/model/analytics_month_data.dart';
import 'package:spendly/feature/analytics/data/model/trend_point_model.dart';

/// Everything the Analytics screen shows for the selected month.
class AnalyticsDataModel {
  const AnalyticsDataModel({required this.month, required this.trend});

  final AnalyticsMonthData month;

  /// 6 months ending with the selected one (oldest first).
  final List<TrendPointModel> trend;

  /// True when the selected month has no income and no expenses.
  bool get isEmpty =>
      month.income.compareTo(Decimal.zero) == 0 &&
      month.expenses.compareTo(Decimal.zero) == 0;
}