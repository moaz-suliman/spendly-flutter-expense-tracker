import 'package:spendly/core/services/api_client.dart';
import 'package:spendly/core/services/app_exception.dart';
import 'package:spendly/feature/transactions/data/model/transaction_draft.dart';
import 'package:spendly/feature/transactions/data/model/transaction_query.dart';

/// Raw Supabase calls for the transactions table. Returns JSON only.
class TransactionsService {
  TransactionsService(this._api);

  final ApiClient _api;

  static const String _path = '/rest/v1/transactions';

  /// The category name and icon come embedded from the categories table.
  static const String _select =
      'id,category_id,title,amount,type,description,transaction_date,'
      'categories(name,icon)';

  Future<List<Map<String, dynamic>>> getTransactions(
    TransactionQuery query, {
    required int limit,
    required int offset,
  }) async {
    final Map<String, dynamic> params = <String, dynamic>{
      'select': _select,
      'order': _orderClause(query.sort),
      'limit': '$limit',
      'offset': '$offset',
    };

    final bool? isIncome = query.isIncome;
    if (isIncome != null) {
      params['type'] = 'eq.${isIncome ? 'income' : 'expense'}';
    }

    // Two filters on the same column use a repeated key.
    final List<String> dateFilters = <String>[
      if (query.from != null) 'gte.${_formatDate(query.from!)}',
      if (query.to != null) 'lte.${_formatDate(query.to!)}',
    ];
    if (dateFilters.isNotEmpty) params['transaction_date'] = dateFilters;

    final String search = _sanitize(query.search);
    if (search.isNotEmpty) {
      final List<String> conditions = <String>['title.ilike.*$search*'];
      if (query.matchingCategoryIds.isNotEmpty) {
        conditions.add(
          'category_id.in.(${query.matchingCategoryIds.join(',')})',
        );
      }
      params['or'] = '(${conditions.join(',')})';
    }

    final dynamic json = await _api.get(_path, query: params);
    if (json is! List) {
      throw const ServerException('Unexpected server response.');
    }
    return json.whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>> createTransaction({
    required String userId,
    required TransactionDraft draft,
  }) async {
    final dynamic json = await _api.post(
      _path,
      query: {'select': _select},
      body: {'user_id': userId, ...draft.toJson()},
    );
    return _firstRow(json, 'Could not save the transaction.');
  }

  Future<Map<String, dynamic>> updateTransaction(
    String id,
    TransactionDraft draft,
  ) async {
    final dynamic json = await _api.patch(
      _path,
      query: {'id': 'eq.$id', 'select': _select},
      body: draft.toJson(),
    );
    // RLS matches zero rows when the update is not allowed.
    return _firstRow(json, 'Could not update the transaction.');
  }

  Future<void> deleteTransaction(String id) async {
    final dynamic json = await _api.delete(
      _path,
      query: {'id': 'eq.$id'},
      headers: {'Prefer': 'return=representation'},
    );
    if (json is! List || json.isEmpty) {
      throw const ServerException('Could not delete the transaction.');
    }
  }

  // ── Helpers ───────────────────────────────────────────────────

  String _orderClause(TransactionSort sort) {
    switch (sort) {
      case TransactionSort.newest:
        return 'transaction_date.desc,created_at.desc,id.desc';
      case TransactionSort.oldest:
        return 'transaction_date.asc,created_at.asc,id.asc';
      case TransactionSort.highestAmount:
        return 'amount.desc,id.desc';
      case TransactionSort.lowestAmount:
        return 'amount.asc,id.asc';
    }
  }

  /// Removes characters that have a meaning in PostgREST filters.
  String _sanitize(String input) {
    return input.replaceAll(RegExp(r'[*,()\\%_"]'), ' ').trim();
  }

  String _formatDate(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Map<String, dynamic> _firstRow(dynamic json, String errorMessage) {
    if (json is List && json.isNotEmpty && json.first is Map<String, dynamic>) {
      return json.first as Map<String, dynamic>;
    }
    throw ServerException(errorMessage);
  }
}