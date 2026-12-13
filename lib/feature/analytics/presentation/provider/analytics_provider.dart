import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:spendly/core/services/app_exception.dart';
import 'package:spendly/feature/analytics/data/model/analytics_data_model.dart';
import 'package:spendly/feature/analytics/data/repositories/analytics_repositories.dart';
import 'package:spendly/feature/transactions/presentation/provider/transactions_provider.dart';

class AnalyticsProvider extends ChangeNotifier {
  AnalyticsProvider(this._repository, this._transactions) {
    final DateTime now = DateTime.now();
    _month = now.month;
    _year = now.year;
    _seenVersion = _transactions.dataVersion;
    _transactions.addListener(_onTransactionsChanged);
  }

  final AnalyticsRepositories _repository;
  final TransactionsProvider _transactions;

  late int _month;
  late int _year;
  AnalyticsDataModel? _data;
  bool _isLoading = false;
  String? _errorMessage;
  int _seenVersion = 0;

  /// Increases on every request, so older responses are ignored.
  int _requestId = 0;

  int get month => _month;
  int get year => _year;
  AnalyticsDataModel? get data => _data;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Selectable years: 3 before the current year to 1 after it.
  List<int> get years {
    final int current = DateTime.now().year;
    return List<int>.generate(5, (int i) => current - 3 + i);
  }

  /// Loads once. Pass [force] to reload (retry button).
  Future<void> load({bool force = false}) async {
    if (_isLoading || (_data != null && !force)) return;
    await _fetch();
  }

  /// Pull to refresh. Returns null on success, otherwise the error message.
  Future<String?> refresh() => _fetch();

  void setMonth(int value) {
    if (value == _month) return;
    _month = value;
    _changePeriod();
  }

  void setYear(int value) {
    if (value == _year) return;
    _year = value;
    _changePeriod();
  }

  /// Clears everything (called on logout so the next user starts clean).
  void reset() {
    _requestId++;
    final DateTime now = DateTime.now();
    _month = now.month;
    _year = now.year;
    _data = null;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  // ── Helpers ───────────────────────────────────────────────────

  /// Old numbers must never be shown under another month's title.
  void _changePeriod() {
    _data = null;
    unawaited(_fetch());
  }

  /// A transaction was added, edited or deleted: reload the numbers.
  void _onTransactionsChanged() {
    final int version = _transactions.dataVersion;
    if (version == _seenVersion) return;
    _seenVersion = version;
    if (_data != null) unawaited(_fetch());
  }

  Future<String?> _fetch() async {
    final int requestId = ++_requestId;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    String? error;
    try {
      final AnalyticsDataModel loaded =
          await _repository.getAnalytics(_month, _year);
      if (requestId != _requestId) return null;
      _data = loaded;
    } on AppException catch (e) {
      if (requestId != _requestId) return null;
      error = e.message;
      // Old data stays on screen when a refresh of the same month fails.
      if (_data == null) _errorMessage = error;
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