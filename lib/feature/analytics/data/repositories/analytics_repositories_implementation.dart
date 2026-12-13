import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';
import 'package:spendly/core/services/app_exception.dart';
import 'package:spendly/feature/analytics/data/model/analytics_data_model.dart';
import 'package:spendly/feature/analytics/data/model/analytics_month_data.dart';
import 'package:spendly/feature/analytics/data/model/category_spending_model.dart';
import 'package:spendly/feature/analytics/data/model/trend_point_model.dart';
import 'package:spendly/feature/analytics/data/repositories/analytics_repositories.dart';
import 'package:spendly/feature/analytics/data/services/analytics_service.dart';

class AnalyticsRepositoriesImplementation implements AnalyticsRepositories {
  AnalyticsRepositoriesImplementation(this._service);

  static const int _trendMonths = 6;

  final AnalyticsService _service;

  @override
  Future<AnalyticsDataModel> getAnalytics(int month, int year) async {
    final DateTime from = DateTime(year, month - (_trendMonths - 1), 1);

    final List<List<Map<String, dynamic>>> results =
        await Future.wait<List<Map<String, dynamic>>>([
      _service.getMonthlyTotals(from),
      _service.getExpenseBreakdown(month, year),
    ]);

    try {
      final Map<String, Map<String, dynamic>> byMonth = {
        for (final Map<String, dynamic> row in results[0])
          _key(DateTime.parse(row['month_start'] as String)): row,
      };

      // Months without transactions are shown as zero.
      final List<TrendPointModel> trend = [
        for (int i = 0; i < _trendMonths; i++)
          _buildPoint(
            DateTime(year, month - (_trendMonths - 1) + i, 1),
            byMonth,
          ),
      ];

      final Map<String, dynamic>? selected = byMonth[_key(DateTime(year, month))];

      final List<CategorySpendingModel> categories = [
        for (final Map<String, dynamic> row in results[1])
          CategorySpendingModel(
            categoryName: (row['name'] as String?) ?? '',
            categoryIcon: (row['icon'] as String?) ?? 'more_horiz',
            amount: _decimal(row['spent']),
          ),
      ];

      return AnalyticsDataModel(
        month: AnalyticsMonthData(
          income: _decimal(selected?['income']),
          categories: categories,
        ),
        trend: trend,
      );
    } on TypeError {
      throw const ServerException('Unexpected server response.');
    } on FormatException {
      throw const ServerException('Unexpected server response.');
    }
  }

  TrendPointModel _buildPoint(
    DateTime month,
    Map<String, Map<String, dynamic>> byMonth,
  ) {
    final Map<String, dynamic>? row = byMonth[_key(month)];
    return TrendPointModel(
      label: DateFormat('MMM').format(month),
      income: _decimal(row?['income']),
      expenses: _decimal(row?['expenses']),
    );
  }

  String _key(DateTime date) => '${date.year}-${date.month}';

  Decimal _decimal(dynamic value) {
    if (value == null) return Decimal.zero;
    return Decimal.tryParse(value.toString()) ?? Decimal.zero;
  }
}