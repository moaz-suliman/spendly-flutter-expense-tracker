import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';
import 'package:spendly/core/services/app_exception.dart';
import 'package:spendly/data/models/category_model.dart';
import 'package:spendly/feature/budgets/data/models/budget_model.dart';
import 'package:spendly/feature/budgets/data/repositories/budgets_repositories.dart';
import 'package:spendly/feature/categories/presentation/provider/categories_provider.dart';
import 'package:spendly/feature/transactions/presentation/provider/transactions_provider.dart';

class BudgetsProvider extends ChangeNotifier {
  BudgetsProvider(this._repository, this._categories, this._transactions) {
    final DateTime now = DateTime.now();
    _month = now.month;
    _year = now.year;
    _seenVersion = _transactions.dataVersion;
    _transactions.addListener(_onTransactionsChanged);
  }

  final BudgetsRepositories _repository;
  final CategoriesProvider _categories;
  final TransactionsProvider _transactions;

  late int _month;
  late int _year;
  List<BudgetModel> _budgets = const [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _errorMessage;
  int _seenVersion = 0;

  /// Increases on every request, so older responses are ignored.
  int _requestId = 0;

  int get month => _month;
  int get year => _year;
  List<BudgetModel> get budgets => _budgets;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get errorMessage => _errorMessage;

  Decimal get totalLimit => _budgets.fold(
        Decimal.zero,
        (Decimal sum, BudgetModel b) => sum + b.limit,
      );

  Decimal get totalSpent => _budgets.fold(
        Decimal.zero,
        (Decimal sum, BudgetModel b) => sum + b.spent,
      );

  /// Expense categories that do not have a budget this month yet.
  List<CategoryModel> get availableCategories {
    final Set<String> used = _budgets.map((BudgetModel b) => b.categoryId).toSet();
    return _categories.expense
        .where((CategoryModel c) => !used.contains(c.id))
        .toList();
  }

  /// Loads once. Pass [force] to reload (retry button).
  Future<void> load({bool force = false}) async {
    if (_isLoading || (_hasLoaded && !force)) return;
    await _fetch();
  }

  /// Pull to refresh. Returns null on success, otherwise the error message.
  Future<String?> refresh() => _fetch();

  // ── Changes (return null on success, otherwise the error message) ──

  Future<String?> add({
    required String categoryId,
    required Decimal limit,
  }) async {
    try {
      await _repository.createBudget(
        categoryId: categoryId,
        limit: limit,
        month: _month,
        year: _year,
      );
    } on AppException catch (e) {
      return e.message;
    }
    await _fetch();
    return null;
  }

  Future<String?> updateLimit(BudgetModel budget, Decimal limit) async {
    try {
      await _repository.updateBudget(budget.id, limit);
    } on AppException catch (e) {
      return e.message;
    }
    await _fetch();
    return null;
  }

  Future<String?> delete(BudgetModel budget) async {
    try {
      await _repository.deleteBudget(budget.id);
    } on AppException catch (e) {
      return e.message;
    }
    _budgets = _budgets.where((BudgetModel b) => b.id != budget.id).toList();
    notifyListeners();
    return null;
  }

  /// Clears everything (called on logout so the next user starts clean).
  void reset() {
    _requestId++;
    final DateTime now = DateTime.now();
    _month = now.month;
    _year = now.year;
    _budgets = const [];
    _isLoading = false;
    _hasLoaded = false;
    _errorMessage = null;
    notifyListeners();
  }

  // ── Helpers ───────────────────────────────────────────────────

  /// A transaction was added, edited or deleted: spending changed.
  void _onTransactionsChanged() {
    final int version = _transactions.dataVersion;
    if (version == _seenVersion) return;
    _seenVersion = version;
    if (_hasLoaded) unawaited(_fetch());
  }

  Future<String?> _fetch() async {
    final int requestId = ++_requestId;
    final DateTime now = DateTime.now();
    _month = now.month;
    _year = now.year;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    String? error;
    try {
      final List<BudgetModel> loaded =
          await _repository.getBudgets(_month, _year);
      if (requestId != _requestId) return null;
      _budgets = loaded;
      _hasLoaded = true;
    } on AppException catch (e) {
      if (requestId != _requestId) return null;
      error = e.message;
      // Old data stays on screen when a refresh fails.
      if (!_hasLoaded) _errorMessage = error;
    } finally {
      if (requestId == _requestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
    return error;
  }

  @override
  void dispose() {
    _transactions.removeListener(_onTransactionsChanged);
    super.dispose();
  }
}