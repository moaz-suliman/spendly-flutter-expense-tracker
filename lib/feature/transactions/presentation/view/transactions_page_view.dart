import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spendly/config/routes/app_routes.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/widgets/app_card.dart';
import 'package:spendly/core/widgets/confirm_dialog.dart';
import 'package:spendly/core/widgets/empty_state.dart';
import 'package:spendly/core/widgets/error_state.dart';
import 'package:spendly/core/widgets/transaction_tile.dart';
import 'package:spendly/data/models/transaction_model.dart';
import 'package:spendly/feature/transactions/data/model/transaction_query.dart';
import 'package:spendly/feature/transactions/presentation/provider/transactions_provider.dart';
import 'package:spendly/feature/transactions/presentation/widget/transaction_date_group.dart';
import 'package:spendly/feature/transactions/presentation/widget/transaction_filter_chips.dart';
import 'package:spendly/feature/transactions/presentation/widget/transaction_sort_button.dart';
import 'package:spendly/feature/transactions/presentation/widget/transactions_search_bar.dart';

class TransactionsPageView extends StatefulWidget {
  const TransactionsPageView({super.key});

  @override
  State<TransactionsPageView> createState() => _TransactionsPageViewState();
}

class _TransactionsPageViewState extends State<TransactionsPageView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<TransactionsProvider>().load();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Loads the next page when the user is near the end of the list.
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.extentAfter < 300) {
      context.read<TransactionsProvider>().loadMore();
    }
  }

  Future<void> _pickDateRange() async {
    final TransactionsProvider provider = context.read<TransactionsProvider>();
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: provider.dateRange,
    );
    if (picked == null || !mounted) return;
    provider.setDateRange(picked);
  }

  void _onEdit(TransactionModel transaction) {
    Navigator.pushNamed(
      context,
      AppRoutes.addTransaction,
      arguments: transaction,
    );
  }

  Future<void> _onDelete(TransactionModel transaction) async {
    final TransactionsProvider provider = context.read<TransactionsProvider>();
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Delete transaction?',
      message: '"${transaction.title}" will be removed permanently.',
    );
    if (!confirmed || !mounted) return;
    final String? error = await provider.delete(transaction);
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final TransactionsProvider provider = context.watch<TransactionsProvider>();

    return Scaffold(
      backgroundColor: AppColor.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Transactions',
                    style: AppTextStyle.headlineLg
                        .copyWith(color: AppColor.inverseSurface),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TransactionsSearchBar(
                          onChanged: provider.setSearch,
                        ),
                      ),
                      const SizedBox(width: 8),
                      TransactionSortButton(
                        selected: provider.sort,
                        onChanged: provider.setSort,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TransactionFilterChips(
                    selected: provider.typeFilter,
                    dateRange: provider.dateRange,
                    onTypeChanged: provider.setTypeFilter,
                    onPickDateRange: _pickDateRange,
                    onClearDateRange: () => provider.setDateRange(null),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
            if (provider.isLoading && provider.items.isNotEmpty)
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

  Widget _buildBody(TransactionsProvider provider) {
    if (provider.items.isEmpty) {
      if (provider.errorMessage != null) {
        return ErrorState(
          message: provider.errorMessage!,
          onRetry: provider.refresh,
        );
      }
      if (provider.isLoading || !provider.hasLoaded) {
        return const Center(child: CircularProgressIndicator());
      }
      return EmptyState(
        title: provider.hasActiveFilters
            ? 'No matching transactions'
            : 'No transactions yet',
        message: provider.hasActiveFilters
            ? 'Try a different search or change the filters.'
            : 'Tap Add to record your first transaction.',
        icon: Icons.receipt_long_outlined,
      );
    }

    // Grouping by day only makes sense when the list is sorted by date.
    final bool byDate = provider.sort == TransactionSort.newest ||
        provider.sort == TransactionSort.oldest;

    return RefreshIndicator(
      color: AppColor.primary,
      onRefresh: provider.refresh,
      child: ListView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        // Bottom padding keeps the last item above the floating button.
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
        children: [
          if (byDate)
            ..._buildDateGroups(provider.items)
          else
            _buildFlatCard(provider.items),
          _buildFooter(provider),
        ],
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Consecutive transactions of the same day share one group.
  List<Widget> _buildDateGroups(List<TransactionModel> items) {
    final List<List<TransactionModel>> groups = [];
    for (final TransactionModel t in items) {
      if (groups.isNotEmpty && _sameDay(groups.last.first.date, t.date)) {
        groups.last.add(t);
      } else {
        groups.add([t]);
      }
    }
    return [
      for (final List<TransactionModel> group in groups) ...[
        TransactionDateGroup(
          date: group.first.date,
          transactions: group,
          onEdit: _onEdit,
          onDelete: _onDelete,
        ),
        const SizedBox(height: 16),
      ],
    ];
  }

  Widget _buildFlatCard(List<TransactionModel> items) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColor.outlineVariant),
            TransactionTile.fromModel(
              transaction: items[i],
              onEdit: () => _onEdit(items[i]),
              onDelete: () => _onDelete(items[i]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFooter(TransactionsProvider provider) {
    if (provider.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (provider.loadMoreError != null) {
      return Column(
        children: [
          Text(
            provider.loadMoreError!,
            textAlign: TextAlign.center,
            style: AppTextStyle.bodySm.copyWith(color: AppColor.error),
          ),
          TextButton(
            onPressed: provider.loadMore,
            child: const Text('Load more'),
          ),
        ],
      );
    }
    return const SizedBox.shrink();
  }
}