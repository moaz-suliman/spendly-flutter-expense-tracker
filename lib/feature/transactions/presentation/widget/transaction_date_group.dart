import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/widgets/app_card.dart';
import 'package:spendly/core/widgets/transaction_tile.dart';
import 'package:spendly/data/models/transaction_model.dart';

/// One day's header plus a card holding that day's transactions.
class TransactionDateGroup extends StatelessWidget {
  const TransactionDateGroup({
    super.key,
    required this.date,
    required this.transactions,
    required this.onEdit,
    required this.onDelete,
  });

  final DateTime date;
  final List<TransactionModel> transactions;
  final ValueChanged<TransactionModel> onEdit;
  final ValueChanged<TransactionModel> onDelete;

  String _headerLabel() {
    final DateTime now = DateTime.now();
    final bool isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;
    return isToday
        ? 'Today · ${DateFormat('MMM d').format(date)}'
        : DateFormat('MMM d, yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            _headerLabel(),
            style: AppTextStyle.labelMd.copyWith(color: AppColor.outline),
          ),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (int i = 0; i < transactions.length; i++) ...[
                if (i > 0)
                  const Divider(height: 1, color: AppColor.outlineVariant),
                TransactionTile.fromModel(
                  transaction: transactions[i],
                  showDate: false,
                  onEdit: () => onEdit(transactions[i]),
                  onDelete: () => onDelete(transactions[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}