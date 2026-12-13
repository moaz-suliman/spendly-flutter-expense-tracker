import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spendly/config/routes/app_routes.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/feature/auth/presentation/provider/auth_provider.dart';

/// Checks the stored session, then opens Dashboard or Login.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final AuthProvider auth = context.read<AuthProvider>();
    // Keep the splash visible for a moment even when the check is instant.
    await Future.wait<void>([
      auth.restoreSession(),
      Future<void>.delayed(const Duration(milliseconds: 1500)),
    ]);
    if (!mounted) return;
    Navigator.pushReplacementNamed(
      context,
      auth.status == AuthStatus.authenticated
          ? AppRoutes.dashboard
          : AppRoutes.login,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.primary,
      body: SafeArea(
        child: SizedBox.expand(
          child: Column(
            children: [
              const Spacer(),
              _buildLogo(),
              const SizedBox(height: 24),
              Text(
                'Spendly',
                style: AppTextStyle.displayLg.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                'Take Control of Your Money.',
                style: AppTextStyle.bodyLg.copyWith(color: Colors.white),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Text(
                  'Personal Finance & Budget Tracker',
                  style: AppTextStyle.bodySm.copyWith(color: Colors.white70),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Icon(
        Icons.credit_card_rounded,
        size: 40,
        color: AppColor.primary,
      ),
    );
  }
}