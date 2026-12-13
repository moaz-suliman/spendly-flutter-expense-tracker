import 'package:flutter/material.dart';
import 'package:spendly/config/routes/app_routes.dart';
import 'package:spendly/data/models/transaction_model.dart';
import 'package:spendly/feature/auth/presentation/view/login_view.dart';
import 'package:spendly/feature/auth/presentation/view/sign_up_view.dart';
import 'package:spendly/feature/dashboard/presentation/view/dashboard_screen.dart';
import 'package:spendly/feature/splash_page/presentation/view/splash_page.dart';
import 'package:spendly/feature/transactions/presentation/view/add_transaction_view.dart';
import 'package:spendly/feature/categories/presentation/view/categories_view.dart';
import 'package:spendly/feature/profile/presentation/view/profile_view.dart';

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _route(const SplashPage(), settings);
      case AppRoutes.login:
        return _route(const LoginView(), settings);
      case AppRoutes.signUp:
        return _route(const SignUpView(), settings);
      case AppRoutes.dashboard:
        return _route(const DashboardScreen(), settings);
      case AppRoutes.addTransaction:
        final Object? args = settings.arguments;
        return _route(
          AddTransactionView(
            transaction: args is TransactionModel ? args : null,
          ),
          settings,
        );
      case AppRoutes.categories:
        return _route(const CategoriesView(), settings);
      case AppRoutes.profile:
        return _route(const ProfileView(), settings);
      default:
        return _route(_UnknownRoutePage(routeName: settings.name), settings);
    }
  }

  static MaterialPageRoute<dynamic> _route(
    Widget page,
    RouteSettings settings,
  ) {
    return MaterialPageRoute<dynamic>(builder: (_) => page, settings: settings);
  }
}

class _UnknownRoutePage extends StatelessWidget {
  const _UnknownRoutePage({this.routeName});

  final String? routeName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text('No route defined for "$routeName"')),
    );
  }
}
