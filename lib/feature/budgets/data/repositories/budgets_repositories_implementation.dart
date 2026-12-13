import 'package:decimal/decimal.dart';
import 'package:spendly/core/services/app_exception.dart';
import 'package:spendly/core/services/secure_storage_service.dart';
import 'package:spendly/feature/budgets/data/models/budget_model.dart';
import 'package:spendly/feature/budgets/data/repositories/budgets_repositories.dart';
import 'package:spendly/feature/budgets/data/services/budgets_service.dart';

class BudgetsRepositoriesImplementation implements BudgetsRepositories {
  BudgetsRepositoriesImplementation({
    required BudgetsService service,
    required SecureStorageService storage,
  })  : _service = service,
        _storage = storage;

  final BudgetsService _service;
  final SecureStorageService _storage;

  @override
  Future<List<BudgetModel>> getBudgets(int month, int year) async {
    final List<List<Map<String, dynamic>>> results =
        await Future.wait<List<Map<String, dynamic>>>([
      _service.getBudgets(month, year),
      _service.getSpending(month, year),
    ]);

    try {
      final Map<String, Decimal> spentByCategory = {
        for (final Map<String, dynamic> row in results[1])
          row['category_id'] as String:
              Decimal.tryParse('${row['spent']}') ?? Decimal.zero,
      };

      return [
        for (final Map<String, dynamic> row in results[0])
          BudgetModel.fromJson(
            row,
            spent: spentByCategory[row['category_id'] as String] ??
                Decimal.zero,
          ),
      ];
    } on TypeError {
      throw const ServerException('Unexpected server response.');
    } on FormatException {
      throw const ServerException('Unexpected server response.');
    }
  }

  @override
  Future<void> createBudget({
    required String categoryId,
    required Decimal limit,
    required int month,
    required int year,
  }) async {
    final String? userId = await _storage.readUserId();
    if (userId == null || userId.isEmpty) throw const UnauthorizedException();

    try {
      await _service.createBudget(
        userId: userId,
        categoryId: categoryId,
        limit: limit,
        month: month,
        year: year,
      );
    } on ConflictException {
      throw const ConflictException(
        'A budget for this category already exists this month.',
      );
    } on ServerException catch (e) {
      // RLS rejects categories that are not visible expense categories.
      if (e.statusCode == 403) {
        throw const ServerException(
          'A budget can only be set for an expense category.',
          statusCode: 403,
        );
      }
      rethrow;
    }
  }

  @override
  Future<void> updateBudget(String id, Decimal limit) {
    return _service.updateBudget(id, limit);
  }

  @override
  Future<void> deleteBudget(String id) {
    return _service.deleteBudget(id);
  }
}