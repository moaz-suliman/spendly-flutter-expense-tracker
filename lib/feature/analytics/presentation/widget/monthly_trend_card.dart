import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/widgets/app_card.dart';
import 'package:spendly/feature/analytics/data/model/trend_point_model.dart';

class MonthlyTrendCard extends StatelessWidget {
  const MonthlyTrendCard({super.key, required this.points});

  /// Oldest month first. The last item is the selected month.
  final List<TrendPointModel> points;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Monthly Trend',
            style:
                AppTextStyle.titleMd.copyWith(color: AppColor.inverseSurface),
          ),
          Text(
            '6-month income vs. spending',
            style: AppTextStyle.bodySm.copyWith(color: AppColor.outline),
          ),
          const SizedBox(height: 16),
          SizedBox(height: 150, child: _buildChart()),
          const SizedBox(height: 12),
          const Divider(color: AppColor.outlineVariant, height: 1),
          const SizedBox(height: 8),
          Row(
            children: [
              _legendItem('Income', AppColor.primary),
              const SizedBox(width: 16),
              _legendItem('Expenses', AppColor.expense),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChart() {
    // Drawing only: the amounts stay Decimal everywhere else.
    double maxValue = 0;
    for (final TrendPointModel p in points) {
      if (p.income.toDouble() > maxValue) maxValue = p.income.toDouble();
      if (p.expenses.toDouble() > maxValue) maxValue = p.expenses.toDouble();
    }
    // Empty data must not produce a zero-height chart.
    final double maxY = maxValue <= 0 ? 100 : maxValue * 1.2;

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: maxY,
        minX: 0,
        maxX: (points.length - 1).toDouble(),
        lineTouchData: const LineTouchData(enabled: false),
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
              interval: 1,
              getTitlesWidget: _buildMonthTitle,
            ),
          ),
        ),
        lineBarsData: [
          _line(
            [
              for (int i = 0; i < points.length; i++)
                FlSpot(i.toDouble(), points[i].income.toDouble()),
            ],
            AppColor.primary,
          ),
          _line(
            [
              for (int i = 0; i < points.length; i++)
                FlSpot(i.toDouble(), points[i].expenses.toDouble()),
            ],
            AppColor.expense,
          ),
        ],
      ),
    );
  }

  LineChartBarData _line(List<FlSpot> spots, Color color) {
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      preventCurveOverShooting: true,
      color: color,
      barWidth: 2.5,
      dotData: FlDotData(
        show: true,
        // Only the last point (selected month) gets a dot.
        checkToShowDot: (FlSpot spot, LineChartBarData barData) =>
            spot.x == spots.last.x,
        getDotPainter: (spot, percent, barData, index) =>
            FlDotCirclePainter(radius: 4, color: color, strokeWidth: 0),
      ),
    );
  }

  Widget _buildMonthTitle(double value, TitleMeta meta) {
    final int index = value.toInt();
    if (index < 0 || index >= points.length) return const SizedBox.shrink();
    final bool isLast = index == points.length - 1;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        points[index].label,
        style: AppTextStyle.labelSm.copyWith(
          color: isLast ? AppColor.inverseSurface : AppColor.outline,
        ),
      ),
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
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