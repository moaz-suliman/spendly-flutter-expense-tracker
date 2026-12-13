import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/utils/currency_formatter.dart';

class BalanceCard extends StatefulWidget {
  const BalanceCard({
    super.key,
    required this.balance,
    required this.monthlyIncome,
    required this.monthlyExpenses,
  });

  final Decimal balance;
  final Decimal monthlyIncome;
  final Decimal monthlyExpenses;

  @override
  State<BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<BalanceCard> {
  static const Color _lightRed = Color(0xFFFF9C9F);
  static const String _hiddenText = '••••••';

  bool _hidden = false;

  String _display(String value) => _hidden ? _hiddenText : value;

  @override
  Widget build(BuildContext context) {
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
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Balance',
                      style:
                          AppTextStyle.bodySm.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _display(
                          CurrencyFormatter.formatDecimal(widget.balance),
                        ),
                        style: AppTextStyle.displayLg
                            .copyWith(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _hidden = !_hidden),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.1),
                ),
                icon: Icon(
                  _hidden
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: Colors.white.withValues(alpha: 0.15), height: 1),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStat(
                  label: 'Monthly Income',
                  value: CurrencyFormatter.signedDecimal(
                    widget.monthlyIncome,
                    isIncome: true,
                  ),
                  color: AppColor.income,
                ),
              ),
              Expanded(
                child: _buildStat(
                  label: 'Monthly Expenses',
                  value: CurrencyFormatter.signedDecimal(
                    widget.monthlyExpenses,
                    isIncome: false,
                  ),
                  color: _lightRed,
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
        Text(label, style: AppTextStyle.bodySm.copyWith(color: color)),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            _display(value),
            style: AppTextStyle.titleMd.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}