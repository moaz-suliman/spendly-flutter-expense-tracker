import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/utils/category_icons.dart';
import 'package:spendly/core/utils/currency_formatter.dart';
import 'package:spendly/core/widgets/app_card.dart';
import 'package:spendly/core/widgets/category_icon_box.dart';
import 'package:spendly/feature/analytics/data/model/category_spending_model.dart';
import 'package:spendly/feature/analytics/presentation/widget/analytics_palette.dart';

class TopSpendingList extends StatelessWidget {
  const TopSpendingList({super.key, required this.categories});

  /// Must be sorted from the highest amount to the lowest.
  final List<CategorySpendingModel> categories;

  @override
  Widget build(BuildContext context) {
    final List<CategorySpendingModel> top = categories.take(3).toList();

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (int i = 0; i < top.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColor.outlineVariant),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  CategoryIconBox(
                    icon: iconForIdentifier(top[i].categoryIcon),
                    iconColor: analyticsColorAt(i),
                    backgroundColor: analyticsColorAt(i).withValues(alpha: 0.12),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      top[i].categoryName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.titleMd
                          .copyWith(color: AppColor.inverseSurface),
                    ),
                  ),
                  Text(
                    CurrencyFormatter.formatDecimal(top[i].amount),
                    style: AppTextStyle.monoMd
                        .copyWith(color: AppColor.inverseSurface),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}