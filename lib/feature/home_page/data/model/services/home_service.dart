import 'package:spendly/core/services/api_client.dart';
import 'package:spendly/core/services/app_exception.dart';

/// Raw Supabase calls (PostgreSQL functions) for Home. Returns JSON only.
class HomeService {
  HomeService(this._api);

  final ApiClient _api;

  /// Total income and expenses of all time, as text values.
  Future<Map<String, dynamic>> getAllTimeTotals() async {
    final dynamic json =
        await _api.post('/rest/v1/rpc/get_all_time_totals', body: {});
    if (json is List && json.isNotEmpty && json.first is Map<String, dynamic>) {
      return json.first as Map<String, dynamic>;
    }
    // No rows means no data yet.
    return <String, dynamic>{};
  }

  /// One row per month that has transactions since [from].
  Future<List<Map<String, dynamic>>> getMonthlyTotals(DateTime from) async {
    final dynamic json = await _api.post(
      '/rest/v1/rpc/get_monthly_totals',
      body: {'p_from': _formatDate(from)},
    );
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