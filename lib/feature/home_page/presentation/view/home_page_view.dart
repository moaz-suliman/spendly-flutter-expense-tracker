import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/utils/currency_formatter.dart';
import 'package:spendly/core/widgets/error_state.dart';
import 'package:spendly/feature/auth/presentation/provider/auth_provider.dart';
import 'package:spendly/feature/home_page/data/model/home_data_model.dart';
import 'package:spendly/feature/home_page/data/model/home_summary_model.dart';
import 'package:spendly/feature/home_page/presentation/provider/home_provider.dart';
import 'package:spendly/feature/home_page/presentation/widget/balance_card.dart';
import 'package:spendly/feature/home_page/presentation/widget/home_header.dart';
import 'package:spendly/feature/home_page/presentation/widget/recent_transactions_section.dart';
import 'package:spendly/feature/home_page/presentation/widget/spending_overview_chart.dart';
import 'package:spendly/feature/home_page/presentation/widget/summary_stat_card.dart';

class HomePageView extends StatefulWidget {
  const HomePageView({super.key, required this.onViewAll});

  /// Switches the dashboard to the Transactions tab.
  final VoidCallback onViewAll;

  @override
  State<HomePageView> createState() => _HomePageViewState();
}

class _HomePageViewState extends State<HomePageView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<HomeProvider>().load();
    });
  }

  Future<void> _onRefresh() async {
    final String? error = await context.read<HomeProvider>().refresh();
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final HomeProvider provider = context.watch<HomeProvider>();
    final String userName = context.select<AuthProvider, String>(
      (AuthProvider a) => a.user?.fullName ?? '',
    );

    return Scaffold(
      backgroundColor: AppColor.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: HomeHeader(userName: userName),
            ),
            Expanded(child: _buildBody(provider)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(HomeProvider provider) {
    final HomeDataModel? data = provider.data;

    if (data == null) {
      if (provider.errorMessage != null) {
        return ErrorState(
          message: provider.errorMessage!,
          onRetry: () => provider.load(force: true),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }

    final HomeSummaryModel summary = data.summary;

    return RefreshIndicator(
      color: AppColor.primary,
      onRefresh: _onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        // Bottom padding keeps the last item above the floating button.
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
        children: [
          BalanceCard(
            balance: summary.balance,
            monthlyIncome: summary.monthlyIncome,
            monthlyExpenses: summary.monthlyExpenses,
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SummaryStatCard(
                  icon: Icons.arrow_downward_rounded,
                  accentColor: AppColor.primary,
                  accentBackground: AppColor.primaryContainer,
                  label: 'Total Income',
                  amountText:
                      CurrencyFormatter.formatDecimal(summary.totalIncome),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SummaryStatCard(
                  icon: Icons.arrow_upward_rounded,
                  accentColor: AppColor.error,
                  accentBackground: AppColor.errorContainer,
                  label: 'Total Expenses',
                  amountText:
                      CurrencyFormatter.formatDecimal(summary.totalExpenses),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SpendingOverviewChart(
            months: data.months,
            currentMonthLabel: DateFormat('MMM yyyy').format(DateTime.now()),
          ),
          const SizedBox(height: 16),
          RecentTransactionsSection(
            transactions: data.recentTransactions,
            onViewAll: widget.onViewAll,
          ),
        ],
      ),
    );
  }
}