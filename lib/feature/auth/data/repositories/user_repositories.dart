import 'package:spendly/feature/auth/data/model/user_model.dart';

abstract class UserRepositories {
  /// Fires when the session is invalid and the user must sign in again.
  Stream<void> get onSessionExpired;

  /// Returns the user of the stored session, or null if there is none.
  Future<UserModel?> restoreSession();

  Future<UserModel> signIn({required String email, required String password});

  Future<UserModel> signUp({
    required String fullName,
    required String email,
    required String password,
  });

  /// Never throws: the local session is always cleared.
  Future<void> signOut();

  Future<void> changePassword(String newPassword);

  Future<UserModel> updateFullName(UserModel user, String fullName);

  /// Saves the currency and/or theme preference. Null values are unchanged.
  Future<void> updatePreferences(
    String userId, {
    String? currency,
    String? theme,
  });
}