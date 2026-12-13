import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spendly/config/routes/app_navigator.dart';
import 'package:spendly/config/routes/app_router.dart';
import 'package:spendly/config/routes/app_routes.dart';
import 'package:spendly/config/routes/theme/app_theme.dart';
import 'package:spendly/core/di/service_locator.dart';
import 'package:spendly/core/services/app_config.dart';
import 'package:spendly/feature/analytics/presentation/provider/analytics_provider.dart';
import 'package:spendly/feature/auth/presentation/provider/auth_provider.dart';
import 'package:spendly/feature/budgets/presentation/provider/budgets_provider.dart';
import 'package:spendly/feature/categories/presentation/provider/categories_provider.dart';
import 'package:spendly/feature/home_page/presentation/provider/home_provider.dart';
import 'package:spendly/feature/transactions/presentation/provider/transactions_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AppConfig.validate();
  setupServiceLocator();
  runApp(const SpendlyApp());
}

class SpendlyApp extends StatefulWidget {
  const SpendlyApp({super.key});

  @override
  State<SpendlyApp> createState() => _SpendlyAppState();
}

class _SpendlyAppState extends State<SpendlyApp> {
  late final AuthProvider _auth = getIt<AuthProvider>();
  late final CategoriesProvider _categories = getIt<CategoriesProvider>();
  late final TransactionsProvider _transactions = getIt<TransactionsProvider>();
  late final HomeProvider _home = getIt<HomeProvider>();
  late final BudgetsProvider _budgets = getIt<BudgetsProvider>();
  late final AnalyticsProvider _analytics = getIt<AnalyticsProvider>();
  bool _wasAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _auth.addListener(_onAuthChanged);
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }

  /// Logout or an expired session clears user data and returns to Login.
  void _onAuthChanged() {
    final bool isAuthenticated = _auth.status == AuthStatus.authenticated;
    if (_wasAuthenticated && !isAuthenticated) {
      // Add every data provider here so the next user starts clean.
      _categories.reset();
      _transactions.reset();
      _home.reset();
      _budgets.reset();
      _analytics.reset();
      navigatorKey.currentState?.pushNamedAndRemoveUntil(
        AppRoutes.login,
        (Route<dynamic> route) => false,
      );
    }
    _wasAuthenticated = isAuthenticated;
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: _auth),
        ChangeNotifierProvider<CategoriesProvider>.value(value: _categories),
        ChangeNotifierProvider<TransactionsProvider>.value(
          value: _transactions,
        ),
        ChangeNotifierProvider<HomeProvider>.value(value: _home),
        ChangeNotifierProvider<BudgetsProvider>.value(value: _budgets),
        ChangeNotifierProvider<AnalyticsProvider>.value(value: _analytics),
      ],
      // Rebuilds only when the theme preference changes.
      child: Selector<AuthProvider, ThemeMode>(
        selector: (BuildContext context, AuthProvider auth) =>
            auth.user?.theme == 'dark' ? ThemeMode.dark : ThemeMode.light,
        builder: (BuildContext context, ThemeMode mode, Widget? child) {
          return MaterialApp(
            title: 'Spendly',
            navigatorKey: navigatorKey,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: mode,
            initialRoute: AppRoutes.splash,
            onGenerateRoute: AppRouter.onGenerateRoute,
          );
        },
      ),
    );
  }
}