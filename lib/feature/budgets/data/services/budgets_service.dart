import 'package:decimal/decimal.dart';
import 'package:spendly/core/services/api_client.dart';
import 'package:spendly/core/services/app_exception.dart';

/// Raw Supabase calls for budgets. Returns JSON only.
class BudgetsService {
  BudgetsService(this._api);

  final ApiClient _api;

  static const String _path = '/rest/v1/budgets';

  /// The category name and icon come embedded from the categories table.
  static const String _select =
      'id,category_id,amount,month,year,categories(name,icon)';

  Future<List<Map<String, dynamic>>> getBudgets(int month, int year) async {
    final dynamic json = await _api.get(
      _path,
      query: {
        'select': _select,
        'month': 'eq.$month',
        'year': 'eq.$year',
        'order': 'created_at.asc,id.asc',
      },
    );
    return _rows(json);
  }

  /// Spent amount per category (text values) for the given month.
  Future<List<Map<String, dynamic>>> getSpending(int month, int year) async {
    final dynamic json = await _api.post(
      '/rest/v1/rpc/get_category_spending',
      body: {'p_month': month, 'p_year': year},
    );
    return _rows(json);
  }

  Future<void> createBudget({
    required String userId,
    required String categoryId,
    required Decimal limit,
    required int month,
    required int year,
  }) async {
    final dynamic json = await _api.post(
      _path,
      body: {
        'user_id': userId,
        'category_id': categoryId,
        // Sent as text so the value is never rounded as a double.
        'amount': limit.toStringAsFixed(2),
        'month': month,
        'year': year,
      },
    );
    _requireRow(json, 'Could not save the budget.');
  }

  Future<void> updateBudget(String id, Decimal limit) async {
    final dynamic json = await _api.patch(
      _path,
      query: {'id': 'eq.$id'},
      body: {'amount': limit.toStringAsFixed(2)},
    );
    // RLS matches zero rows when the update is not allowed.
    _requireRow(json, 'Could not update the budget.');
  }

  Future<void> deleteBudget(String id) async {
    final dynamic json = await _api.delete(
      _path,
      query: {'id': 'eq.$id'},
      headers: {'Prefer': 'return=representation'},
    );
    _requireRow(json, 'Could not delete the budget.');
  }

  // ── Helpers ───────────────────────────────────────────────────

  List<Map<String, dynamic>> _rows(dynamic json) {
    if (json is! List) {
      throw const ServerException('Unexpected server response.');
    }
    return json.whereType<Map<String, dynamic>>().toList();
  }

  void _requireRow(dynamic json, String message) {
    if (json is! List || json.isEmpty) throw ServerException(message);
  }
}