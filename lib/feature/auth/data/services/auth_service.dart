import 'package:spendly/core/services/api_client.dart';
import 'package:spendly/core/services/app_exception.dart';

/// Raw Supabase calls for Auth and the profiles table. Returns JSON only.
class AuthService {
  AuthService(this._api);

  final ApiClient _api;

  Stream<void> get onSessionExpired => _api.onSessionExpired;

  Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
  }) async {
    final dynamic json = await _api.post(
      '/auth/v1/token',
      query: {'grant_type': 'password'},
      body: {'email': email, 'password': password},
      authenticated: false,
    );
    return _asMap(json);
  }

  /// Returns a session when email confirmation is off, otherwise only a user.
  Future<Map<String, dynamic>> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final dynamic json = await _api.post(
      '/auth/v1/signup',
      body: {
        'email': email,
        'password': password,
        'data': {'full_name': fullName},
      },
      authenticated: false,
    );
    return _asMap(json);
  }

  /// Signs out this device only.
  Future<void> signOut() async {
    await _api.post('/auth/v1/logout', query: {'scope': 'local'});
  }

  Future<Map<String, dynamic>> getAuthUser() async {
    return _asMap(await _api.get('/auth/v1/user'));
  }

  Future<void> updatePassword(String newPassword) async {
    await _api.put('/auth/v1/user', body: {'password': newPassword});
  }

  Future<Map<String, dynamic>?> getProfile(String userId) async {
    final dynamic json = await _api.get(
      '/rest/v1/profiles',
      query: {
        'id': 'eq.$userId',
        'select': 'full_name,preferred_currency,theme',
      },
    );
    if (json is List && json.isNotEmpty && json.first is Map<String, dynamic>) {
      return json.first as Map<String, dynamic>;
    }
    return null;
  }

  Future<void> updateProfileName(String userId, String fullName) {
    return updateProfile(userId, {'full_name': fullName});
  }

  /// Updates any profile columns (name, currency, theme).
  Future<void> updateProfile(String userId, Map<String, dynamic> fields) async {
    final dynamic json = await _api.patch(
      '/rest/v1/profiles',
      query: {'id': 'eq.$userId'},
      body: fields,
    );
    // RLS silently matches zero rows when the update is not allowed.
    if (json is! List || json.isEmpty) {
      throw const ServerException('Could not update your profile.');
    }
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    throw const ServerException('Unexpected server response.');
  }
}