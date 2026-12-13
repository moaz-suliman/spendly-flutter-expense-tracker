import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:spendly/core/services/app_exception.dart';
import 'package:spendly/core/utils/currency_formatter.dart';
import 'package:spendly/feature/auth/data/model/user_model.dart';
import 'package:spendly/feature/auth/data/repositories/user_repositories.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// App-wide auth state: current user, preferences, loading and errors.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository) {
    _expiredSubscription = _repository.onSessionExpired.listen((_) {
      _setUser(null);
      _status = AuthStatus.unauthenticated;
      notifyListeners();
    });
  }

  final UserRepositories _repository;
  StreamSubscription<void>? _expiredSubscription;

  AuthStatus _status = AuthStatus.unknown;
  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Single place that changes the user, so the display currency follows it.
  void _setUser(UserModel? value) {
    _user = value;
    CurrencyFormatter.setCurrency(value?.preferredCurrency ?? 'USD');
  }

  /// Called by the splash screen to decide where to go.
  Future<void> restoreSession() async {
    try {
      final UserModel? restored = await _repository.restoreSession();
      _setUser(restored);
      _status =
          restored == null ? AuthStatus.unauthenticated : AuthStatus.authenticated;
    } on AppException catch (e) {
      // Offline at startup: the stored session is kept for the next launch.
      _setUser(null);
      _status = AuthStatus.unauthenticated;
      _errorMessage = e.message;
    }
    notifyListeners();
  }

  Future<bool> login({required String email, required String password}) {
    return _run(() async {
      _setUser(await _repository.signIn(email: email, password: password));
      _status = AuthStatus.authenticated;
    });
  }

  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _run(() async {
      _setUser(
        await _repository.signUp(
          fullName: fullName,
          email: email,
          password: password,
        ),
      );
      _status = AuthStatus.authenticated;
    });
  }

  Future<void> logout() async {
    await _repository.signOut();
    _setUser(null);
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<bool> changePassword(String newPassword) {
    return _run(() => _repository.changePassword(newPassword));
  }

  Future<bool> updateFullName(String fullName) {
    final UserModel? current = _user;
    if (current == null) return Future<bool>.value(false);
    return _run(() async {
      _setUser(await _repository.updateFullName(current, fullName));
    });
  }

  /// Changes currency and/or theme. The screen updates immediately and the
  /// old values return if saving fails.
  /// Returns null on success, otherwise the error message.
  Future<String?> updatePreferences({String? currency, String? theme}) async {
    final UserModel? current = _user;
    if (current == null) return 'You are not signed in.';

    _setUser(current.copyWith(preferredCurrency: currency, theme: theme));
    notifyListeners();
    try {
      await _repository.updatePreferences(
        current.id,
        currency: currency,
        theme: theme,
      );
      return null;
    } on AppException catch (e) {
      // Revert only if the same user is still signed in.
      if (_user?.id == current.id) {
        _setUser(current);
        notifyListeners();
      }
      return e.message;
    }
  }

  /// Runs [action] with loading and error handling. Returns true on success.
  /// Ignored while another action is running (prevents double submit).
  Future<bool> _run(Future<void> Function() action) async {
    if (_isLoading) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _expiredSubscription?.cancel();
    super.dispose();
  }
}