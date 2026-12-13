import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/utils/currency_formatter.dart';
import 'package:spendly/core/widgets/app_card.dart';

class AmountInputCard extends StatelessWidget {
  const AmountInputCard({
    super.key,
    required this.controller,
    required this.isIncome,
    this.validator,
  });

  final TextEditingController controller;
  final bool isIncome;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    final Color color = isIncome ? AppColor.primary : AppColor.error;

    return AppCard(
      child: Column(
        children: [
          Text(
            'Amount (${CurrencyFormatter.code})',
            style: AppTextStyle.labelMd.copyWith(color: AppColor.outline),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  '${isIncome ? '+' : '-'}${CurrencyFormatter.symbol}',
                  style: AppTextStyle.headlineLg.copyWith(color: color),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 170,
                child: TextFormField(
                  controller: controller,
                  validator: validator,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,2}'),
                    ),
                  ],
                  style: AppTextStyle.displayLg
                      .copyWith(color: AppColor.inverseSurface),
                  decoration: InputDecoration(
                    hintText: '0.00',
                    hintStyle: AppTextStyle.displayLg
                        .copyWith(color: AppColor.outlineVariant),
                    errorStyle:
                        AppTextStyle.bodySm.copyWith(color: AppColor.error),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}