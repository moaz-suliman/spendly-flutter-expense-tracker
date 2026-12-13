import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:spendly/core/services/app_exception.dart';
import 'package:spendly/feature/home_page/data/model/home_data_model.dart';
import 'package:spendly/feature/home_page/data/model/repositories/home_repositories.dart';
import 'package:spendly/feature/transactions/presentation/provider/transactions_provider.dart';

class HomeProvider extends ChangeNotifier {
  HomeProvider(this._repository, this._transactions) {
    _seenVersion = _transactions.dataVersion;
    _transactions.addListener(_onTransactionsChanged);
  }

  final HomeRepositories _repository;
  final TransactionsProvider _transactions;

  HomeDataModel? _data;
  bool _isLoading = false;
  String? _errorMessage;
  int _seenVersion = 0;

  /// Increases on every request, so older responses are ignored.
  int _requestId = 0;

  HomeDataModel? get data => _data;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _data != null;
  String? get errorMessage => _errorMessage;

  /// Loads once. Pass [force] to reload (retry button).
  Future<void> load({bool force = false}) async {
    if (_isLoading || (_data != null && !force)) return;
    await _fetch();
  }

  /// Pull to refresh. Returns null on success, otherwise the error message.
  Future<String?> refresh() => _fetch();

  /// Clears everything (called on logout so the next user starts clean).
  void reset() {
    _requestId++;
    _data = null;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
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
      final HomeDataModel loaded = await _repository.getHomeData();
      if (requestId != _requestId) return null;
      _data = loaded;
    } on AppException catch (e) {
      if (requestId != _requestId) return null;
      error = e.message;
      // Old data stays on screen when a refresh fails.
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