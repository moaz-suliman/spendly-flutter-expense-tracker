import 'package:decimal/decimal.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/utils/currency_formatter.dart';
import 'package:spendly/core/widgets/app_card.dart';
import 'package:spendly/core/widgets/empty_state.dart';
import 'package:spendly/feature/analytics/data/model/category_spending_model.dart';
import 'package:spendly/feature/analytics/presentation/widget/analytics_palette.dart';

class ExpenseDistributionCard extends StatelessWidget {
  const ExpenseDistributionCard({
    super.key,
    required this.categories,
    required this.periodLabel,
  });

  /// Must be sorted from the highest amount to the lowest.
  final List<CategorySpendingModel> categories;
  final String periodLabel;

  Decimal get _total => categories.fold(
        Decimal.zero,
        (Decimal sum, CategorySpendingModel c) => sum + c.amount,
      );

  @override
  Widget build(BuildContext context) {
    final bool hasData = _total.compareTo(Decimal.zero) > 0;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Expense Distribution',
                style: AppTextStyle.titleMd
                    .copyWith(color: AppColor.inverseSurface),
              ),
              Text(
                periodLabel,
                style: AppTextStyle.labelSm.copyWith(color: AppColor.outline),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (!hasData)
            const EmptyState(
              title: 'No expenses',
              message: 'There are no expenses in this month.',
              icon: Icons.donut_large_rounded,
            )
          else
            Row(
              children: [
                _buildDonut(),
                const SizedBox(width: 16),
                Expanded(child: _buildLegend()),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildDonut() {
    return SizedBox(
      width: 130,
      height: 130,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 45,
              pieTouchData: PieTouchData(enabled: false),
              sections: [
                // Drawing only: the amounts stay Decimal everywhere else.
                for (int i = 0; i < categories.length; i++)
                  PieChartSectionData(
                    value: categories[i].amount.toDouble(),
                    color: analyticsColorAt(i),
                    radius: 20,
                    showTitle: false,
                  ),
              ],
            ),
          ),
          SizedBox(
            width: 76,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Total',
                  style: AppTextStyle.bodySm.copyWith(color: AppColor.outline),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    CurrencyFormatter.formatDecimal(_total),
                    style: AppTextStyle.titleMd
                        .copyWith(color: AppColor.inverseSurface),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    final double total = _total.toDouble();
    return Column(
      children: [
        for (int i = 0; i < categories.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: analyticsColorAt(i),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    categories[i].categoryName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.bodySm
                        .copyWith(color: AppColor.inverseSurface),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  // total is greater than zero here (checked in build).
                  '${(categories[i].amount.toDouble() / total * 100).round()}%',
                  style: AppTextStyle.labelMd
                      .copyWith(color: AppColor.inverseSurface),
                ),
              ],
            ),
          ),
      ],
    );
  }
}