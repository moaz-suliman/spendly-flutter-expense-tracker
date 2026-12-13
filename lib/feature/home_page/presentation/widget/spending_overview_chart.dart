import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/widgets/app_card.dart';
import 'package:spendly/feature/home_page/data/model/monthly_summary_model.dart';

/// Income vs. expenses for the last months. The last item is the current month.
class SpendingOverviewChart extends StatelessWidget {
  const SpendingOverviewChart({
    super.key,
    required this.months,
    required this.currentMonthLabel,
  });

  final List<MonthlySummaryModel> months;
  final String currentMonthLabel;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTop(),
          const SizedBox(height: 16),
          SizedBox(height: 170, child: _buildChart()),
          const SizedBox(height: 12),
          const Divider(color: AppColor.outlineVariant, height: 1),
          const SizedBox(height: 8),
          _buildLegend(),
        ],
      ),
    );
  }

  Widget _buildTop() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Spending Overview',
                style: AppTextStyle.titleMd.copyWith(
                  color: AppColor.inverseSurface,
                ),
              ),
              Text(
                'Income vs. expenses',
                style: AppTextStyle.bodySm.copyWith(color: AppColor.outline),
              ),
            ],
          ),
        ),
        // TODO: month picker in a later step.
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColor.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColor.outlineVariant),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                currentMonthLabel,
                style: AppTextStyle.labelMd.copyWith(
                  color: AppColor.inverseSurface,
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: AppColor.outline,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChart() {
    double maxValue = 0;
    for (final MonthlySummaryModel m in months) {
      if (m.income.toDouble() > maxValue) maxValue = m.income.toDouble();
      if (m.expenses.toDouble() > maxValue) maxValue = m.expenses.toDouble();
    }
    // Empty data must not produce a zero-height chart.
    final double maxY = maxValue <= 0 ? 100 : maxValue * 1.2;

    return BarChart(
      BarChartData(
        maxY: maxY,
        alignment: BarChartAlignment.spaceAround,
        barTouchData: BarTouchData(enabled: false),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 4,
          getDrawingHorizontalLine: (double value) => const FlLine(
            color: AppColor.outlineVariant,
            strokeWidth: 1,
            dashArray: [4, 4],
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          topTitles: const AxisTitles(),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: _buildMonthTitle,
            ),
          ),
        ),
        barGroups: [for (int i = 0; i < months.length; i++) _buildGroup(i)],
      ),
    );
  }

  Widget _buildMonthTitle(double value, TitleMeta meta) {
    final int index = value.toInt();
    if (index < 0 || index >= months.length) return const SizedBox.shrink();
    final bool isCurrent = index == months.length - 1;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        months[index].monthLabel,
        style: AppTextStyle.labelSm.copyWith(
          color: isCurrent ? AppColor.inverseSurface : AppColor.outline,
        ),
      ),
    );
  }

  BarChartGroupData _buildGroup(int index) {
    final MonthlySummaryModel month = months[index];
    final bool isCurrent = index == months.length - 1;
    return BarChartGroupData(
      x: index,
      barsSpace: 4,
      barRods: [
        BarChartRodData(
          toY: month.income.toDouble(),
          width: 12,
          color: isCurrent ? AppColor.emeraldBrand : AppColor.primary,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        ),
        BarChartRodData(
          toY: month.expenses.toDouble(),
          width: 12,
          color: AppColor.expense,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        ),
      ],
    );
  }

  Widget _buildLegend() {
    return Row(
      children: [
        _legendItem('Income', AppColor.primary),
        const SizedBox(width: 16),
        _legendItem('Expenses', AppColor.expense),
        const Spacer(),
        // TODO: open the Analytics tab or a report in a later step.
        Text(
          'Full report',
          style: AppTextStyle.labelMd.copyWith(color: AppColor.primary),
        ),
      ],
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTextStyle.bodySm.copyWith(color: AppColor.outline),
        ),
      ],
    );
  }
}
