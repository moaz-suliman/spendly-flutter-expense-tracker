import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/widgets/confirm_dialog.dart';
import 'package:spendly/core/widgets/empty_state.dart';
import 'package:spendly/core/widgets/error_state.dart';
import 'package:spendly/data/models/category_model.dart';
import 'package:spendly/feature/budgets/data/models/budget_model.dart';
import 'package:spendly/feature/budgets/presentation/provider/budgets_provider.dart';
import 'package:spendly/feature/budgets/presentation/widget/budget_form_sheet.dart';
import 'package:spendly/feature/budgets/presentation/widget/budget_summary_card.dart';
import 'package:spendly/feature/budgets/presentation/widget/budget_warning_banner.dart';
import 'package:spendly/feature/budgets/presentation/widget/category_budget_card.dart';
import 'package:spendly/feature/categories/presentation/provider/categories_provider.dart';

class BudgetsPageView extends StatefulWidget {
  const BudgetsPageView({super.key});

  @override
  State<BudgetsPageView> createState() => _BudgetsPageViewState();
}

class _BudgetsPageViewState extends State<BudgetsPageView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CategoriesProvider>().load();
      context.read<BudgetsProvider>().load();
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _onRefresh() async {
    final String? error = await context.read<BudgetsProvider>().refresh();
    if (error != null && mounted) _showMessage(error);
  }

  Future<void> _onAdd() async {
    final BudgetsProvider provider = context.read<BudgetsProvider>();
    final CategoriesProvider categories = context.read<CategoriesProvider>();

    // The list of available categories needs the categories to be loaded.
    await categories.load();
    if (!mounted) return;
    if (!categories.hasLoaded) {
      _showMessage(categories.errorMessage ?? 'Could not load categories');
      return;
    }

    final List<CategoryModel> available = provider.availableCategories;
    if (available.isEmpty) {
      _showMessage('Every expense category already has a budget this month');
      return;
    }

    final BudgetFormResult? result = await showBudgetFormSheet(
      context,
      title: 'Add Budget',
      availableCategories: available,
    );
    final limit = result?.limit;
    if (result == null || result.delete || limit == null || !mounted) return;

    final String? error =
        await provider.add(categoryId: result.categoryId, limit: limit);
    if (error != null && mounted) _showMessage(error);
  }

  Future<void> _onOpen(BudgetModel budget) async {
    final BudgetsProvider provider = context.read<BudgetsProvider>();
    final BudgetFormResult? result = await showBudgetFormSheet(
      context,
      title: 'Edit Budget',
      budget: budget,
    );
    if (result == null || !mounted) return;

    if (result.delete) {
      final bool confirmed = await showConfirmDialog(
        context,
        title: 'Delete budget?',
        message: 'The ${budget.categoryName} budget will be removed.',
      );
      if (!confirmed || !mounted) return;
      final String? error = await provider.delete(budget);
      if (error != null && mounted) _showMessage(error);
      return;
    }

    final limit = result.limit;
    if (limit == null || limit == budget.limit) return;
    final String? error = await provider.updateLimit(budget, limit);
    if (error != null && mounted) _showMessage(error);
  }

  @override
  Widget build(BuildContext context) {
    final BudgetsProvider provider = context.watch<BudgetsProvider>();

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
            Expanded(child: _buildBody(provider)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BudgetsProvider provider) {
    if (!provider.hasLoaded) {
      if (provider.errorMessage != null) {
        return ErrorState(
          message: provider.errorMessage!,
          onRetry: () => provider.load(force: true),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.budgets.isEmpty) {
      return RefreshIndicator(
        color: AppColor.primary,
        onRefresh: _onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 80),
            EmptyState(
              title: 'No budgets yet',
              message: 'Tap Add Budget to set a monthly limit.',
              icon: Icons.account_balance_wallet_outlined,
            ),
          ],
        ),
      );
    }

    final List<BudgetModel> warnings = provider.budgets
        .where((BudgetModel b) => b.percent >= 80)
        .toList();

    return RefreshIndicator(
      color: AppColor.primary,
      onRefresh: _onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        // Bottom padding keeps the last item above the floating button.
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
        children: [
          BudgetSummaryCard(
            totalLimit: provider.totalLimit,
            totalSpent: provider.totalSpent,
          ),
          for (final BudgetModel budget in warnings) ...[
            const SizedBox(height: 12),
            BudgetWarningBanner(budget: budget),
          ],
          const SizedBox(height: 20),
          Text(
            'Category Budgets',
            style:
                AppTextStyle.titleMd.copyWith(color: AppColor.inverseSurface),
          ),
          const SizedBox(height: 12),
          for (final BudgetModel budget in provider.budgets) ...[
            CategoryBudgetCard(
              budget: budget,
              onTap: () => _onOpen(budget),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader(BudgetsProvider provider) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Monthly Budgets',
                style: AppTextStyle.headlineMd
                    .copyWith(color: AppColor.inverseSurface),
              ),
              Text(
                DateFormat('MMMM yyyy')
                    .format(DateTime(provider.year, provider.month)),
                style: AppTextStyle.bodySm.copyWith(color: AppColor.outline),
              ),
            ],
          ),
        ),
        FilledButton.icon(
          onPressed: provider.hasLoaded ? _onAdd : null,
          style: FilledButton.styleFrom(
            backgroundColor: AppColor.primary,
            foregroundColor: Colors.white,
            textStyle: AppTextStyle.labelMd,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Add Budget'),
        ),
      ],
    );
  }
}