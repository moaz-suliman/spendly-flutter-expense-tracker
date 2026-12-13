import 'package:flutter/material.dart';
import 'package:spendly/config/routes/app_routes.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/utils/validators.dart';
import 'package:spendly/core/widgets/app_button.dart';
import 'package:spendly/core/widgets/app_text_field.dart';
import 'package:provider/provider.dart';
import 'package:spendly/feature/auth/presentation/provider/auth_provider.dart';
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onLoginPressed() async {
    if (!_formKey.currentState!.validate()) return;
    final AuthProvider auth = context.read<AuthProvider>();
    final bool success = await auth.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (success) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.dashboard,
        (Route<dynamic> route) => false,
      );
    } else if (auth.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage!)),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBrandHeader(),
                    const SizedBox(height: 32),
                    Text(
                      'Welcome back',
                      style: AppTextStyle.headlineLg
                          .copyWith(color: AppColor.inverseSurface),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Sign in to review your monthly budgets and recent transactions.',
                      style:
                          AppTextStyle.bodyMd.copyWith(color: AppColor.outline),
                    ),
                    const SizedBox(height: 24),
                    _buildFormCard(),
                  ],
                ),
              ),
            ),
            _buildFooter(context),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandHeader() {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColor.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.account_balance_wallet_rounded,
            size: 22,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Spendly',
              style: AppTextStyle.titleMd
                  .copyWith(color: AppColor.inverseSurface),
            ),
            Text(
              'Take Control of Your Money.',
              style: AppTextStyle.bodySm.copyWith(color: AppColor.outline),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.outlineVariant),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            AppTextField(
              label: 'Email',
              hint: 'alex.morgan@spendly.app',
              prefixIcon: Icons.mail_outline_rounded,
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: Validators.email,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Password',
              hint: 'Enter your password',
              prefixIcon: Icons.lock_outline_rounded,
              controller: _passwordController,
              isPassword: true,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _onLoginPressed(),
              validator: (value) =>
                  Validators.requiredField(value, fieldName: 'Password'),
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Log In',
              isLoading: context.select<AuthProvider, bool>(
                (AuthProvider a) => a.isLoading,
              ),
              onPressed: _onLoginPressed,
            ),          ],
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'New to Spendly?',
            style: AppTextStyle.bodyMd.copyWith(color: AppColor.outline),
          ),
          TextButton(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.signUp),
            child: Text(
              'Create account',
              style: AppTextStyle.labelLg.copyWith(color: AppColor.primary),
            ),
          ),
        ],
      ),
    );
  }
}