import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/widgets/app_card.dart';
import 'package:spendly/core/widgets/category_icon_box.dart';

/// Small card used for Total Income and Total Expenses.
class SummaryStatCard extends StatelessWidget {
  const SummaryStatCard({
    super.key,
    required this.icon,
    required this.accentColor,
    required this.accentBackground,
    required this.label,
    required this.amountText,
    this.changeText,
  });

  final IconData icon;
  final Color accentColor;
  final Color accentBackground;
  final String label;
  final String amountText;
  final String? changeText;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CategoryIconBox(
                icon: icon,
                iconColor: accentColor,
                backgroundColor: accentBackground,
                size: 36,
              ),
              if (changeText != null)
                Text(
                  changeText!,
                  style: AppTextStyle.labelMd.copyWith(color: accentColor),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: AppTextStyle.bodySm.copyWith(color: AppColor.outline),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amountText,
              maxLines: 1,
              style:
                  AppTextStyle.titleLg.copyWith(color: AppColor.inverseSurface),
            ),
          ),
        ],
      ),
    );
  }
}