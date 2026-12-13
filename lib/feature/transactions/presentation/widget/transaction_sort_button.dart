import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/feature/transactions/data/model/transaction_query.dart';

/// Square button that opens the sort menu.
class TransactionSortButton extends StatelessWidget {
  const TransactionSortButton({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final TransactionSort selected;
  final ValueChanged<TransactionSort> onChanged;

  static const Map<TransactionSort, String> _labels = {
    TransactionSort.newest: 'Newest first',
    TransactionSort.oldest: 'Oldest first',
    TransactionSort.highestAmount: 'Highest amount',
    TransactionSort.lowestAmount: 'Lowest amount',
  };

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<TransactionSort>(
      tooltip: 'Sort',
      initialValue: selected,
      onSelected: onChanged,
      color: AppColor.surfaceContainerLowest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (BuildContext context) => [
        for (final MapEntry<TransactionSort, String> entry in _labels.entries)
          PopupMenuItem<TransactionSort>(
            value: entry.key,
            child: Text(
              entry.value,
              style: AppTextStyle.bodyMd.copyWith(
                color: entry.key == selected
                    ? AppColor.primary
                    : AppColor.inverseSurface,
              ),
            ),
          ),
      ],
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColor.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColor.outlineVariant),
        ),
        child: const Icon(
          Icons.swap_vert_rounded,
          size: 22,
          color: AppColor.inverseSurface,
        ),
      ),
    );
  }
}