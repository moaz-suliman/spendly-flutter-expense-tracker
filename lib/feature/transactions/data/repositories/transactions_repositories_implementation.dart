import 'package:spendly/core/services/app_exception.dart';
import 'package:spendly/core/services/secure_storage_service.dart';
import 'package:spendly/data/models/transaction_model.dart';
import 'package:spendly/feature/transactions/data/model/transaction_draft.dart';
import 'package:spendly/feature/transactions/data/model/transaction_query.dart';
import 'package:spendly/feature/transactions/data/repositories/transactions_repositories.dart';
import 'package:spendly/feature/transactions/data/services/transactions_service.dart';

class TransactionsRepositoriesImplementation
    implements TransactionsRepositories {
  TransactionsRepositoriesImplementation({
    required TransactionsService service,
    required SecureStorageService storage,
  })  : _service = service,
        _storage = storage;

  final TransactionsService _service;
  final SecureStorageService _storage;

  @override
  Future<List<TransactionModel>> getTransactions(
    TransactionQuery query, {
    required int limit,
    required int offset,
  }) async {
    final List<Map<String, dynamic>> rows =
        await _service.getTransactions(query, limit: limit, offset: offset);
    return rows.map(_parse).toList();
  }

  @override
  Future<TransactionModel> createTransaction(TransactionDraft draft) async {
    final String? userId = await _storage.readUserId();
    if (userId == null || userId.isEmpty) throw const UnauthorizedException();

    try {
      final Map<String, dynamic> row = await _service.createTransaction(
        userId: userId,
        draft: draft,
      );
      return _parse(row);
    } on ServerException catch (e) {
      throw _friendly(e);
    }
  }

  @override
  Future<TransactionModel> updateTransaction(
    String id,
    TransactionDraft draft,
  ) async {
    try {
      return _parse(await _service.updateTransaction(id, draft));
    } on ServerException catch (e) {
      throw _friendly(e);
    }
  }

  @override
  Future<void> deleteTransaction(String id) {
    return _service.deleteTransaction(id);
  }

  // ── Helpers ───────────────────────────────────────────────────

  TransactionModel _parse(Map<String, dynamic> row) {
    try {
      return TransactionModel.fromJson(row);
    } on TypeError {
      throw const ServerException('Unexpected server response.');
    }
  }

  /// RLS rejects a category that does not exist, is not the user's,
  /// or has a different type than the transaction.
  AppException _friendly(ServerException e) {
    if (e.statusCode == 403) {
      return const ServerException(
        'This transaction cannot be saved with the selected category.',
        statusCode: 403,
      );
    }
    return e;
  }
}