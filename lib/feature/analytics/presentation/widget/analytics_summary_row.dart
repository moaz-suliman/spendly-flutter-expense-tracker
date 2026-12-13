import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/utils/currency_formatter.dart';

class AnalyticsSummaryRow extends StatelessWidget {
  const AnalyticsSummaryRow({
    super.key,
    required this.income,
    required this.expenses,
  });

  final Decimal income;
  final Decimal expenses;

  @override
  Widget build(BuildContext context) {
    // Net Savings = Total Income - Total Expenses.
    final Decimal net = income - expenses;

    return Row(
      children: [
        Expanded(
          child: _StatBox(
            label: 'Income',
            value: CurrencyFormatter.formatDecimal(income),
            valueColor: AppColor.primary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatBox(
            label: 'Expenses',
            value: CurrencyFormatter.formatDecimal(expenses),
            valueColor: AppColor.error,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatBox(
            label: 'Net Saved',
            value: CurrencyFormatter.formatDecimal(net),
            valueColor: Colors.white,
            dark: true,
          ),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.label,
    required this.value,
    required this.valueColor,
    this.dark = false,
  });

  final String label;
  final String value;
  final Color valueColor;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: dark ? AppColor.secondary : AppColor.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: dark ? AppColor.secondary : AppColor.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyle.bodySm
                .copyWith(color: dark ? Colors.white70 : AppColor.outline),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTextStyle.titleMd.copyWith(color: valueColor),
            ),
          ),
        ],
      ),
    );
  }
}