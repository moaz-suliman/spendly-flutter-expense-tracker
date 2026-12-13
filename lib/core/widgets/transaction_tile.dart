import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/utils/category_icons.dart';
import 'package:spendly/core/utils/currency_formatter.dart';
import 'package:spendly/core/widgets/category_icon_box.dart';
import 'package:spendly/data/models/transaction_model.dart';

/// One transaction row. Edit/Delete icons show only when callbacks are given.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.amountText,
    required this.isIncome,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  /// Builds a tile from a [TransactionModel].
  /// Set [showDate] to false when the date is already shown by a group header.
  factory TransactionTile.fromModel({
    Key? key,
    required TransactionModel transaction,
    bool showDate = true,
    VoidCallback? onTap,
    VoidCallback? onEdit,
    VoidCallback? onDelete,
  }) {
    final bool income = transaction.isIncome;
    return TransactionTile(
      key: key,
      title: transaction.title,
      subtitle: showDate
          ? '${transaction.categoryName} · ${_dateLabel(transaction.date)}'
          : transaction.categoryName,
      amountText:
          CurrencyFormatter.signedDecimal(transaction.amount, isIncome: income),
      isIncome: income,
      icon: iconForIdentifier(transaction.categoryIcon),
      iconColor: income ? AppColor.primary : AppColor.error,
      iconBackground:
          income ? AppColor.primaryContainer : AppColor.errorContainer,
      onTap: onTap,
      onEdit: onEdit,
      onDelete: onDelete,
    );
  }

  final String title;
  final String subtitle;
  final String amountText;
  final bool isIncome;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  static String _dateLabel(DateTime date) {
    final DateTime now = DateTime.now();
    final bool isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;
    return isToday ? 'Today' : DateFormat('MMM d').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            CategoryIconBox(
              icon: icon,
              iconColor: iconColor,
              backgroundColor: iconBackground,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.titleMd
                        .copyWith(color: AppColor.inverseSurface),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        AppTextStyle.bodySm.copyWith(color: AppColor.outline),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              amountText,
              style: AppTextStyle.monoMd.copyWith(
                color: isIncome ? AppColor.primary : AppColor.error,
              ),
            ),
            if (onEdit != null)
              IconButton(
                onPressed: onEdit,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.edit_outlined,
                    size: 18, color: AppColor.outline),
              ),
            if (onDelete != null)
              IconButton(
                onPressed: onDelete,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.delete_outline_rounded,
                    size: 18, color: AppColor.error),
              ),
          ],
        ),
      ),
    );
  }
}