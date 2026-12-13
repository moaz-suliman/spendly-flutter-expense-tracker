import 'package:spendly/core/services/app_exception.dart';
import 'package:spendly/core/services/secure_storage_service.dart';
import 'package:spendly/feature/auth/data/model/user_model.dart';
import 'package:spendly/feature/auth/data/repositories/user_repositories.dart';
import 'package:spendly/feature/auth/data/services/auth_service.dart';

class UserRepositoriesImplementation implements UserRepositories {
  UserRepositoriesImplementation({
    required AuthService service,
    required SecureStorageService storage,
  })  : _service = service,
        _storage = storage;

  final AuthService _service;
  final SecureStorageService _storage;

  @override
  Stream<void> get onSessionExpired => _service.onSessionExpired;

  @override
  Future<UserModel?> restoreSession() async {
    final String? token = await _storage.readAccessToken();
    if (token == null || token.isEmpty) return null;

    try {
      // ApiClient refreshes the token by itself if it has expired.
      final Map<String, dynamic> authUser = await _service.getAuthUser();
      return _loadUser(authUser);
    } on UnauthorizedException {
      return null;
    }
  }

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final Map<String, dynamic> session =
        await _service.signIn(email: email, password: password);
    return _startSession(session);
  }

  @override
  Future<UserModel> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final Map<String, dynamic> json = await _service.signUp(
      fullName: fullName,
      email: email,
      password: password,
    );
    if (json['access_token'] is! String) {
      // Happens when "Confirm email" is enabled in Supabase.
      throw const AppException(
        'Account created. Confirm your email, then sign in.',
      );
    }
    return _startSession(json);
  }

  @override
  Future<void> signOut() async {
    try {
      await _service.signOut();
    } on AppException {
      // The local session must be cleared even if the server is unreachable.
    } finally {
      await _storage.clear();
    }
  }

  @override
  Future<void> changePassword(String newPassword) {
    return _service.updatePassword(newPassword);
  }

  @override
  Future<UserModel> updateFullName(UserModel user, String fullName) async {
    await _service.updateProfileName(user.id, fullName);
    return user.copyWith(fullName: fullName);
  }

  @override
  Future<void> updatePreferences(
    String userId, {
    String? currency,
    String? theme,
  }) {
    final Map<String, dynamic> fields = {
      'preferred_currency': ?currency,
      'theme': ?theme,
    };
    if (fields.isEmpty) return Future<void>.value();
    return _service.updateProfile(userId, fields);
  }

  // ── Helpers ───────────────────────────────────────────────────

  Future<UserModel> _startSession(Map<String, dynamic> session) async {
    final dynamic access = session['access_token'];
    final dynamic refresh = session['refresh_token'];
    final dynamic authUser = session['user'];
    if (access is! String ||
        refresh is! String ||
        authUser is! Map<String, dynamic> ||
        authUser['id'] is! String) {
      throw const ServerException('Unexpected server response.');
    }

    await _storage.saveTokens(accessToken: access, refreshToken: refresh);
    await _storage.saveUserId(authUser['id'] as String);
    return _loadUser(authUser);
  }

  Future<UserModel> _loadUser(Map<String, dynamic> authUser) async {
    final dynamic id = authUser['id'];
    if (id is! String) {
      throw const ServerException('Unexpected server response.');
    }

    Map<String, dynamic>? profile;
    try {
      profile = await _service.getProfile(id);
    } on UnauthorizedException {
      rethrow;
    } on AppException {
      // Missing profile must not block sign-in: fall back to auth metadata.
      profile = null;
    }
    return UserModel.fromJson(authUser, profile: profile);
  }
}