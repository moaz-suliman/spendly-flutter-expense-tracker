import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/widgets/empty_state.dart';
import 'package:spendly/core/widgets/error_state.dart';
import 'package:spendly/feature/analytics/data/model/analytics_data_model.dart';
import 'package:spendly/feature/analytics/presentation/provider/analytics_provider.dart';
import 'package:spendly/feature/analytics/presentation/widget/analytics_period_selector.dart';
import 'package:spendly/feature/analytics/presentation/widget/analytics_summary_row.dart';
import 'package:spendly/feature/analytics/presentation/widget/expense_distribution_card.dart';
import 'package:spendly/feature/analytics/presentation/widget/monthly_trend_card.dart';
import 'package:spendly/feature/analytics/presentation/widget/top_spending_list.dart';

class AnalyticsPageView extends StatefulWidget {
  const AnalyticsPageView({super.key});

  @override
  State<AnalyticsPageView> createState() => _AnalyticsPageViewState();
}

class _AnalyticsPageViewState extends State<AnalyticsPageView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AnalyticsProvider>().load();
    });
  }

  Future<void> _onRefresh() async {
    final String? error = await context.read<AnalyticsProvider>().refresh();
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AnalyticsProvider provider = context.watch<AnalyticsProvider>();

    return Scaffold(
      backgroundColor: AppColor.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: _buildHeader(provider),
            ),
            if (provider.isLoading && provider.data != null)
              const LinearProgressIndicator(
                minHeight: 2,
                color: AppColor.primary,
                backgroundColor: AppColor.surfaceContainer,
              ),
            Expanded(child: _buildBody(provider)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AnalyticsProvider provider) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Analytics',
            style: AppTextStyle.headlineMd
                .copyWith(color: AppColor.inverseSurface),
          ),
        ),
        AnalyticsPeriodSelector(
          month: provider.month,
          year: provider.year,
          years: provider.years,
          onMonthChanged: provider.setMonth,
          onYearChanged: provider.setYear,
        ),
      ],
    );
  }

  Widget _buildBody(AnalyticsProvider provider) {
    final AnalyticsDataModel? data = provider.data;

    if (data == null) {
      if (provider.errorMessage != null) {
        return ErrorState(
          message: provider.errorMessage!,
          onRetry: () => provider.load(force: true),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }

    if (data.isEmpty) {
      return RefreshIndicator(
        color: AppColor.primary,
        onRefresh: _onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 80),
            EmptyState(
              title: 'No data for this month',
              message: 'Pick another month or add some transactions.',
              icon: Icons.pie_chart_outline_rounded,
            ),
          ],
        ),
      );
    }

    final String periodLabel = DateFormat('MMM yyyy')
        .format(DateTime(provider.year, provider.month));

    return RefreshIndicator(
      color: AppColor.primary,
      onRefresh: _onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        // Bottom padding keeps the last item above the floating button.
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
        children: [
          AnalyticsSummaryRow(
            income: data.month.income,
            expenses: data.month.expenses,
          ),
          const SizedBox(height: 16),
          ExpenseDistributionCard(
            categories: data.month.sortedCategories,
            periodLabel: periodLabel,
          ),
          const SizedBox(height: 16),
          MonthlyTrendCard(points: data.trend),
          const SizedBox(height: 20),
          Text(
            'Top Spending Categories',
            style:
                AppTextStyle.titleMd.copyWith(color: AppColor.inverseSurface),
          ),
          const SizedBox(height: 12),
          TopSpendingList(categories: data.month.sortedCategories),
        ],
      ),
    );
  }
}