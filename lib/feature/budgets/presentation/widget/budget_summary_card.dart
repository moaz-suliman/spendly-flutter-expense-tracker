import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/utils/currency_formatter.dart';
import 'package:spendly/core/widgets/app_progress_bar.dart';

class BudgetSummaryCard extends StatelessWidget {
  const BudgetSummaryCard({
    super.key,
    required this.totalLimit,
    required this.totalSpent,
  });

  final Decimal totalLimit;
  final Decimal totalSpent;

  static const Color _lightGreen = Color(0xFF6EE7A8);
  static const Color _lightRed = Color(0xFFFF9C9F);

  @override
  Widget build(BuildContext context) {
    final double percent = totalLimit.compareTo(Decimal.zero) <= 0
        ? 0
        : totalSpent.toDouble() / totalLimit.toDouble() * 100;
    final Decimal remaining = totalLimit - totalSpent;
    final bool over = remaining.compareTo(Decimal.zero) < 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.secondary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Monthly Budget',
                      style:
                          AppTextStyle.bodySm.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        CurrencyFormatter.formatDecimal(totalLimit),
                        style: AppTextStyle.headlineLg
                            .copyWith(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: (over ? _lightRed : _lightGreen)
                      .withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${percent.round()}% used',
                  style: AppTextStyle.labelSm
                      .copyWith(color: over ? _lightRed : _lightGreen),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppProgressBar(
            value: percent / 100,
            color: over ? _lightRed : _lightGreen,
            trackColor: Colors.white.withValues(alpha: 0.15),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStat(
                  label: 'Total Spent',
                  value: CurrencyFormatter.formatDecimal(totalSpent),
                  color: Colors.white,
                ),
              ),
              Expanded(
                child: _buildStat(
                  label: 'Remaining',
                  value: CurrencyFormatter.formatDecimal(remaining),
                  color: over ? _lightRed : _lightGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStat({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyle.bodySm.copyWith(color: Colors.white70)),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value, style: AppTextStyle.titleMd.copyWith(color: color)),
        ),
      ],
    );
  }
}