import 'package:decimal/decimal.dart';
import 'package:spendly/feature/budgets/data/models/budget_model.dart';

abstract class BudgetsRepositories {
  Future<List<BudgetModel>> getBudgets(int month, int year);

  Future<void> createBudget({
    required String categoryId,
    required Decimal limit,
    required int month,
    required int year,
  });

  Future<void> updateBudget(String id, Decimal limit);

  Future<void> deleteBudget(String id);
}