import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';

enum TransactionTypeFilter { all, expenses, income }

class TransactionFilterChips extends StatelessWidget {
  const TransactionFilterChips({
    super.key,
    required this.selected,
    required this.dateRange,
    required this.onTypeChanged,
    required this.onPickDateRange,
    required this.onClearDateRange,
  });

  final TransactionTypeFilter selected;
  final DateTimeRange? dateRange;
  final ValueChanged<TransactionTypeFilter> onTypeChanged;
  final VoidCallback onPickDateRange;
  final VoidCallback onClearDateRange;

  String _rangeLabel() {
    final DateTimeRange? range = dateRange;
    if (range == null) return 'Date range';
    final DateFormat format = DateFormat('MMM d');
    return '${format.format(range.start)} - ${format.format(range.end)}';
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterChipButton(
            label: 'All',
            selected: selected == TransactionTypeFilter.all,
            onTap: () => onTypeChanged(TransactionTypeFilter.all),
          ),
          const SizedBox(width: 8),
          _FilterChipButton(
            label: 'Expenses',
            selected: selected == TransactionTypeFilter.expenses,
            onTap: () => onTypeChanged(TransactionTypeFilter.expenses),
          ),
          const SizedBox(width: 8),
          _FilterChipButton(
            label: 'Income',
            selected: selected == TransactionTypeFilter.income,
            onTap: () => onTypeChanged(TransactionTypeFilter.income),
          ),
          const SizedBox(width: 8),
          _FilterChipButton(
            label: _rangeLabel(),
            icon: Icons.calendar_today_outlined,
            selected: dateRange != null,
            onTap: onPickDateRange,
            onClear: dateRange == null ? null : onClearDateRange,
          ),
        ],
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.onClear,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final Color foreground = selected ? Colors.white : AppColor.inverseSurface;

    return Material(
      color: selected ? AppColor.primary : AppColor.surfaceContainerLowest,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? AppColor.primary : AppColor.outlineVariant,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: foreground),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: AppTextStyle.labelMd.copyWith(color: foreground),
              ),
              if (onClear != null) ...[
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: onClear,
                  child: Icon(Icons.close_rounded, size: 14, color: foreground),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}