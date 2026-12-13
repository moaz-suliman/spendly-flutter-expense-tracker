import 'package:spendly/core/services/api_client.dart';
import 'package:spendly/core/services/app_exception.dart';

/// Raw Supabase calls (PostgreSQL functions) for Analytics. Returns JSON only.
class AnalyticsService {
  AnalyticsService(this._api);

  final ApiClient _api;

  /// One row per month that has transactions since [from].
  Future<List<Map<String, dynamic>>> getMonthlyTotals(DateTime from) async {
    final dynamic json = await _api.post(
      '/rest/v1/rpc/get_monthly_totals',
      body: {'p_from': _formatDate(from)},
    );
    return _rows(json);
  }

  /// Expense total per category for the month, highest first.
  Future<List<Map<String, dynamic>>> getExpenseBreakdown(
    int month,
    int year,
  ) async {
    final dynamic json = await _api.post(
      '/rest/v1/rpc/get_expense_breakdown',
      body: {'p_month': month, 'p_year': year},
    );
    return _rows(json);
  }

  List<Map<String, dynamic>> _rows(dynamic json) {
    if (json is! List) {
      throw const ServerException('Unexpected server response.');
    }
    return json.whereType<Map<String, dynamic>>().toList();
  }

  String _formatDate(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}