import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spendly/config/routes/app_routes.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/feature/analytics/presentation/view/analytics_page_view.dart';
import 'package:spendly/feature/auth/presentation/provider/auth_provider.dart';
import 'package:spendly/feature/budgets/presentation/view/budgets_page_view.dart';
import 'package:spendly/feature/home_page/presentation/view/home_page_view.dart';
import 'package:spendly/feature/transactions/presentation/view/transactions_page_view.dart';

/// Navigation shell only: bottom bar + the four main tabs.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const int _transactionsIndex = 1;

  int _pageNumber = 0;

  @override
  Widget build(BuildContext context) {
    // The key changes with the currency so every tab redraws its amounts.
    // The data itself stays in the providers and is not reloaded.
    final String currency = context.select<AuthProvider, String>(
      (AuthProvider a) => a.user?.preferredCurrency ?? 'USD',
    );

    // Built here (not static const) because Home needs a callback.
    final List<Widget> pages = <Widget>[
      HomePageView(
        onViewAll: () => setState(() => _pageNumber = _transactionsIndex),
      ),
      const TransactionsPageView(),
      const BudgetsPageView(),
      const AnalyticsPageView(),
    ];

    return Scaffold(
      backgroundColor: AppColor.background,
      body: IndexedStack(
        index: _pageNumber,
        children: [
          for (int i = 0; i < pages.length; i++)
            KeyedSubtree(key: ValueKey('$i-$currency'), child: pages[i]),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.addTransaction),
        backgroundColor: AppColor.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text('Add', style: AppTextStyle.labelLg),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _pageNumber,
        onTap: (int value) => setState(() => _pageNumber = value),
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColor.surfaceContainerLowest,
        selectedItemColor: AppColor.primary,
        unselectedItemColor: AppColor.outline,
        selectedLabelStyle: AppTextStyle.labelSm,
        unselectedLabelStyle: AppTextStyle.labelSm,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long_rounded),
            label: 'Transactions',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet_outlined),
            activeIcon: Icon(Icons.account_balance_wallet_rounded),
            label: 'Budgets',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart_outline_rounded),
            activeIcon: Icon(Icons.pie_chart_rounded),
            label: 'Analytics',
          ),
        ],
      ),
    );
  }
}