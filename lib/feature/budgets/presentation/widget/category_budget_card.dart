import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/utils/category_icons.dart';
import 'package:spendly/core/utils/currency_formatter.dart';
import 'package:spendly/core/widgets/app_card.dart';
import 'package:spendly/core/widgets/app_progress_bar.dart';
import 'package:spendly/core/widgets/category_icon_box.dart';
import 'package:spendly/core/widgets/status_chip.dart';
import 'package:spendly/feature/budgets/data/models/budget_model.dart';

class CategoryBudgetCard extends StatelessWidget {
  const CategoryBudgetCard({
    super.key,
    required this.budget,
    required this.onTap,
  });

  final BudgetModel budget;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double percent = budget.percent;
    final bool exceeded = budget.isExceeded;
    final bool warning = percent >= 80;

    final Color accent = exceeded
        ? AppColor.error
        : (warning ? AppColor.warning : AppColor.primary);
    final Color accentBackground = exceeded
        ? AppColor.errorContainer
        : (warning ? AppColor.warningContainer : AppColor.primaryContainer);
    final Color borderColor = exceeded
        ? AppColor.error
        : (warning ? AppColor.warningAccent : AppColor.outlineVariant);

    return AppCard(
      onTap: onTap,
      borderColor: borderColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CategoryIconBox(
                icon: iconForIdentifier(budget.categoryIcon),
                iconColor: accent,
                backgroundColor: accentBackground,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      budget.categoryName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.titleMd
                          .copyWith(color: AppColor.inverseSurface),
                    ),
                    Text(
                      'Budget: ${CurrencyFormatter.formatDecimal(budget.limit)}',
                      style: AppTextStyle.bodySm
                          .copyWith(color: AppColor.outline),
                    ),
                  ],
                ),
              ),
              StatusChip(
                text: '${percent.round()}%',
                textColor: accent,
                backgroundColor: accentBackground,
                icon: warning ? Icons.warning_amber_rounded : null,
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppProgressBar(
            value: percent / 100,
            color: exceeded
                ? AppColor.error
                : (warning ? AppColor.warningAccent : AppColor.primary),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Spent: ${CurrencyFormatter.formatDecimal(budget.spent)}',
                style: AppTextStyle.bodySm.copyWith(color: AppColor.outline),
              ),
              Text(
                exceeded
                    ? 'Over by: ${CurrencyFormatter.formatDecimal(budget.remaining.abs())}'
                    : 'Remaining: ${CurrencyFormatter.formatDecimal(budget.remaining)}',
                style: AppTextStyle.labelMd.copyWith(
                  color: exceeded ? AppColor.error : AppColor.inverseSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}