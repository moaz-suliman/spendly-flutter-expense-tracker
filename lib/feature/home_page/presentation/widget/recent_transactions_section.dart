import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/widgets/app_card.dart';
import 'package:spendly/core/widgets/empty_state.dart';
import 'package:spendly/core/widgets/transaction_tile.dart';
import 'package:spendly/data/models/transaction_model.dart';

class RecentTransactionsSection extends StatelessWidget {
  const RecentTransactionsSection({
    super.key,
    required this.transactions,
    required this.onViewAll,
  });

  final List<TransactionModel> transactions;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Transactions',
              style: AppTextStyle.titleMd
                  .copyWith(color: AppColor.inverseSurface),
            ),
            TextButton(
              onPressed: onViewAll,
              child: Text(
                'View All',
                style: AppTextStyle.labelMd.copyWith(color: AppColor.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (transactions.isEmpty)
          const AppCard(
            child: EmptyState(
              title: 'No transactions yet',
              message: 'Tap Add to record your first transaction.',
            ),
          )
        else
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (int i = 0; i < transactions.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 1, color: AppColor.outlineVariant),
                  TransactionTile.fromModel(transaction: transactions[i]),
                ],
              ],
            ),
          ),
      ],
    );
  }
}