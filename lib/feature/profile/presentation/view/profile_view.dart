import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spendly/config/routes/app_routes.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/utils/currency_formatter.dart';
import 'package:spendly/core/widgets/app_back_button.dart';
import 'package:spendly/core/widgets/app_button.dart';
import 'package:spendly/core/widgets/app_card.dart';
import 'package:spendly/core/widgets/confirm_dialog.dart';
import 'package:spendly/feature/auth/data/model/user_model.dart';
import 'package:spendly/feature/auth/presentation/provider/auth_provider.dart';
import 'package:spendly/feature/profile/presentation/widget/change_password_sheet.dart';
import 'package:spendly/feature/profile/presentation/widget/edit_name_sheet.dart';
import 'package:spendly/feature/profile/presentation/widget/preference_dropdown.dart';
import 'package:spendly/feature/profile/presentation/widget/profile_user_card.dart';
import 'package:spendly/feature/profile/presentation/widget/settings_row.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  static const Map<String, String> _themes = {
    'light': 'Light',
    'dark': 'Dark',
  };

  /// "USD ($)", "JOD (JD)"...
  static final Map<String, String> _currencies = {
    for (final MapEntry<String, String> e in CurrencyFormatter.symbols.entries)
      e.key: '${e.key} (${e.value.trim()})',
  };

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _onEditName(BuildContext context) async {
    final AuthProvider auth = context.read<AuthProvider>();
    final String? name = await showEditNameSheet(
      context,
      currentName: auth.user?.fullName ?? '',
    );
    if (name == null || !context.mounted) return;
    final bool success = await auth.updateFullName(name);
    if (!context.mounted) return;
    _showMessage(
      context,
      success
          ? 'Profile updated'
          : (auth.errorMessage ?? 'Could not update your profile'),
    );
  }

  Future<void> _onChangePassword(BuildContext context) async {
    final AuthProvider auth = context.read<AuthProvider>();
    final String? newPassword = await showChangePasswordSheet(context);
    if (newPassword == null || !context.mounted) return;
    final bool success = await auth.changePassword(newPassword);
    if (!context.mounted) return;
    _showMessage(
      context,
      success
          ? 'Password updated'
          : (auth.errorMessage ?? 'Could not update your password'),
    );
  }

  Future<void> _onPreferenceChanged(
    BuildContext context, {
    String? currency,
    String? theme,
  }) async {
    final String? error = await context
        .read<AuthProvider>()
        .updatePreferences(currency: currency, theme: theme);
    if (error != null && context.mounted) _showMessage(context, error);
  }

  Future<void> _onLogOut(BuildContext context) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Log out?',
      message: 'You will need to sign in again to see your data.',
      confirmLabel: 'Log Out',
    );
    if (!confirmed || !context.mounted) return;
    // main.dart listens to the auth state and opens Login after logout.
    await context.read<AuthProvider>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final UserModel? user = context.watch<AuthProvider>().user;
    final String currency =
        _currencies.containsKey(user?.preferredCurrency)
            ? user!.preferredCurrency
            : 'USD';
    final String theme =
        _themes.containsKey(user?.theme) ? user!.theme : 'light';

    return Scaffold(
      backgroundColor: AppColor.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              ProfileUserCard(
                fullName: user?.fullName ?? '',
                email: user?.email ?? '',
                onEdit: () => _onEditName(context),
              ),
              const SizedBox(height: 20),
              _buildSectionTitle('Preferences'),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SettingsRow(
                      icon: Icons.attach_money_rounded,
                      title: 'Currency',
                      trailing: PreferenceDropdown(
                        value: currency,
                        items: _currencies,
                        onChanged: (String value) => _onPreferenceChanged(
                          context,
                          currency: value,
                        ),
                      ),
                    ),
                    const Divider(height: 1, color: AppColor.outlineVariant),
                    SettingsRow(
                      icon: Icons.contrast_rounded,
                      title: 'Theme',
                      trailing: PreferenceDropdown(
                        value: theme,
                        items: _themes,
                        onChanged: (String value) =>
                            _onPreferenceChanged(context, theme: value),
                      ),
                    ),
                    const Divider(height: 1, color: AppColor.outlineVariant),
                    SettingsRow(
                      icon: Icons.category_outlined,
                      title: 'Manage Categories',
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColor.outline,
                      ),
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.categories),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _buildSectionTitle('Security'),
              AppCard(
                padding: EdgeInsets.zero,
                child: SettingsRow(
                  icon: Icons.lock_outline_rounded,
                  title: 'Change Password',
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColor.outline,
                  ),
                  onTap: () => _onChangePassword(context),
                ),
              ),
              const SizedBox(height: 24),
              AppButton(
                label: 'Log Out',
                icon: Icons.logout_rounded,
                variant: AppButtonVariant.destructiveOutlined,
                onPressed: () => _onLogOut(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const AppBackButton(),
        const SizedBox(width: 12),
        Text(
          'Profile & Settings',
          style:
              AppTextStyle.headlineMd.copyWith(color: AppColor.inverseSurface),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: AppTextStyle.labelMd.copyWith(color: AppColor.outline),
      ),
    );
  }
}