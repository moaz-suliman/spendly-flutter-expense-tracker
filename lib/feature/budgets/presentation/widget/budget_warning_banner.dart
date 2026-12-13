import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/utils/currency_formatter.dart';
import 'package:spendly/feature/budgets/data/models/budget_model.dart';

class BudgetWarningBanner extends StatelessWidget {
  const BudgetWarningBanner({super.key, required this.budget});

  final BudgetModel budget;

  String _message() {
    if (budget.isExceeded) {
      return '${budget.categoryName} exceeded its monthly limit by '
          '${CurrencyFormatter.formatDecimal(budget.remaining.abs())}.';
    }
    return '${budget.categoryName} is at ${budget.percent.round()}% of its '
        'monthly limit (${CurrencyFormatter.formatDecimal(budget.remaining)} '
        'remaining).';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.warningContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 20,
            color: AppColor.warning,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _message(),
              style: AppTextStyle.bodySm.copyWith(color: AppColor.warning),
            ),
          ),
        ],
      ),
    );
  }
}