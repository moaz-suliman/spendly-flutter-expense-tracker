/// Signed-in user: Supabase Auth user merged with the profiles row.
class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    this.preferredCurrency = 'USD',
    this.theme = 'light',
  });

  final String id;
  final String email;
  final String fullName;
  final String preferredCurrency;

  /// 'light' or 'dark'.
  final String theme;

  /// [authUser] comes from /auth/v1, [profile] from the profiles table.
  factory UserModel.fromJson(
    Map<String, dynamic> authUser, {
    Map<String, dynamic>? profile,
  }) {
    final dynamic metadata = authUser['user_metadata'];
    final dynamic metaName = metadata is Map ? metadata['full_name'] : null;
    final dynamic profileName = profile?['full_name'];
    final dynamic currency = profile?['preferred_currency'];
    final dynamic theme = profile?['theme'];

    return UserModel(
      id: authUser['id'] as String,
      email: (authUser['email'] as String?) ?? '',
      fullName: (profileName is String && profileName.isNotEmpty)
          ? profileName
          : (metaName is String ? metaName : ''),
      preferredCurrency: currency is String ? currency : 'USD',
      theme: theme is String ? theme : 'light',
    );
  }

  UserModel copyWith({
    String? fullName,
    String? preferredCurrency,
    String? theme,
  }) {
    return UserModel(
      id: id,
      email: email,
      fullName: fullName ?? this.fullName,
      preferredCurrency: preferredCurrency ?? this.preferredCurrency,
      theme: theme ?? this.theme,
    );
  }
}