import 'dart:async';

import 'package:flutter/material.dart';
import 'package:spendly/core/services/app_exception.dart';
import 'package:spendly/data/models/category_model.dart';
import 'package:spendly/data/models/transaction_model.dart';
import 'package:spendly/feature/categories/presentation/provider/categories_provider.dart';
import 'package:spendly/feature/transactions/data/model/transaction_draft.dart';
import 'package:spendly/feature/transactions/data/model/transaction_query.dart';
import 'package:spendly/feature/transactions/data/repositories/transactions_repositories.dart';
import 'package:spendly/feature/transactions/presentation/widget/transaction_filter_chips.dart';

class TransactionsProvider extends ChangeNotifier {
  TransactionsProvider(this._repository, this._categories);

  static const int pageSize = 20;

  final TransactionsRepositories _repository;
  final CategoriesProvider _categories;

  /// Increases after every add, edit or delete (Home listens to it).
  int _dataVersion = 0;
  List<TransactionModel> _items = const [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasLoaded = false;
  bool _hasMore = false;
  String? _errorMessage;
  String? _loadMoreError;

  TransactionTypeFilter _typeFilter = TransactionTypeFilter.all;
  DateTimeRange? _dateRange;
  String _search = '';
  TransactionSort _sort = TransactionSort.newest;

  /// Increases on every new first-page request, so older responses are ignored.
  int _requestId = 0;
  Timer? _debounce;
  int get dataVersion => _dataVersion;
  List<TransactionModel> get items => _items;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasLoaded => _hasLoaded;
  bool get hasMore => _hasMore;
  String? get errorMessage => _errorMessage;
  String? get loadMoreError => _loadMoreError;
  TransactionTypeFilter get typeFilter => _typeFilter;
  DateTimeRange? get dateRange => _dateRange;
  TransactionSort get sort => _sort;

  bool get hasActiveFilters =>
      _search.isNotEmpty ||
      _typeFilter != TransactionTypeFilter.all ||
      _dateRange != null;

  /// Loads the first page once. Pass [force] to reload (retry).
  Future<void> load({bool force = false}) async {
    if (_isLoading || (_hasLoaded && !force)) return;
    await _fetchFirstPage();
  }

  Future<void> refresh() => _fetchFirstPage();

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;
    final int requestId = _requestId;
    _isLoadingMore = true;
    _loadMoreError = null;
    notifyListeners();
    try {
      final List<TransactionModel> more = await _repository.getTransactions(
        _buildQuery(),
        limit: pageSize,
        offset: _items.length,
      );
      if (requestId != _requestId) return;
      _items = [..._items, ...more];
      _hasMore = more.length == pageSize;
    } on AppException catch (e) {
      if (requestId == _requestId) _loadMoreError = e.message;
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // ── Filters ───────────────────────────────────────────────────

  void setSearch(String value) {
    final String text = value.trim();
    if (text == _search) return;
    _search = text;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _fetchFirstPage);
  }

  void setTypeFilter(TransactionTypeFilter value) {
    if (value == _typeFilter) return;
    _typeFilter = value;
    _fetchFirstPage();
  }

  void setDateRange(DateTimeRange? value) {
    _dateRange = value;
    _fetchFirstPage();
  }

  void setSort(TransactionSort value) {
    if (value == _sort) return;
    _sort = value;
    _fetchFirstPage();
  }

  // ── Changes (return null on success, otherwise the error message) ──

  Future<String?> add(TransactionDraft draft) async {
    try {
      await _repository.createTransaction(draft);
    } on AppException catch (e) {
      return e.message;
    }
    _dataVersion++;
    unawaited(_fetchFirstPage());
    return null;
  }

  Future<String?> update(String id, TransactionDraft draft) async {
    try {
      await _repository.updateTransaction(id, draft);
    } on AppException catch (e) {
      return e.message;
    }
    _dataVersion++;
    unawaited(_fetchFirstPage());
    return null;
  }

  Future<String?> delete(TransactionModel transaction) async {
    try {
      await _repository.deleteTransaction(transaction.id);
    } on AppException catch (e) {
      return e.message;
    }
    _items = _items
        .where((TransactionModel t) => t.id != transaction.id)
        .toList();
    _dataVersion++;
    notifyListeners();
    return null;
  }

  /// Clears everything (called on logout so the next user starts clean).
  void reset() {
    _debounce?.cancel();
    _requestId++;
    _items = const [];
    _isLoading = false;
    _isLoadingMore = false;
    _hasLoaded = false;
    _hasMore = false;
    _errorMessage = null;
    _loadMoreError = null;
    _typeFilter = TransactionTypeFilter.all;
    _dateRange = null;
    _search = '';
    _sort = TransactionSort.newest;
    notifyListeners();
  }

  // ── Helpers ───────────────────────────────────────────────────

  Future<void> _fetchFirstPage() async {
    final int requestId = ++_requestId;
    _isLoading = true;
    _isLoadingMore = false;
    _errorMessage = null;
    _loadMoreError = null;
    notifyListeners();
    try {
      // Needed to turn a category-name search into category ids.
      if (_search.isNotEmpty) await _categories.load();
      final List<TransactionModel> page = await _repository.getTransactions(
        _buildQuery(),
        limit: pageSize,
        offset: 0,
      );
      if (requestId != _requestId) return;
      _items = page;
      _hasMore = page.length == pageSize;
      _hasLoaded = true;
    } on AppException catch (e) {
      if (requestId != _requestId) return;
      _items = const [];
      _hasMore = false;
      _errorMessage = e.message;
    } finally {
      if (requestId == _requestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  TransactionQuery _buildQuery() {
    final String needle = _search.toLowerCase();
    final List<String> categoryIds = needle.isEmpty
        ? <String>[]
        : <CategoryModel>[..._categories.expense, ..._categories.income]
              .where((CategoryModel c) => c.name.toLowerCase().contains(needle))
              .map((CategoryModel c) => c.id)
              .toList();

    return TransactionQuery(
      isIncome: _typeFilter == TransactionTypeFilter.all
          ? null
          : _typeFilter == TransactionTypeFilter.income,
      from: _dateRange?.start,
      to: _dateRange?.end,
      search: _search,
      matchingCategoryIds: categoryIds,
      sort: _sort,
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
