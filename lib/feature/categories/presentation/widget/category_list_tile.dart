import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/utils/category_icons.dart';
import 'package:spendly/core/widgets/category_icon_box.dart';
import 'package:spendly/data/models/category_model.dart';

/// One category row. Edit and Delete show only when callbacks are given
/// (system categories get none).
class CategoryListTile extends StatelessWidget {
  const CategoryListTile({
    super.key,
    required this.category,
    this.onEdit,
    this.onDelete,
  });

  final CategoryModel category;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final bool income = category.isIncome;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          CategoryIconBox(
            icon: iconForIdentifier(category.icon),
            iconColor: income ? AppColor.primary : AppColor.error,
            backgroundColor:
                income ? AppColor.primaryContainer : AppColor.errorContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  AppTextStyle.titleMd.copyWith(color: AppColor.inverseSurface),
            ),
          ),
          if (category.isSystem)
            Text(
              'Default',
              style: AppTextStyle.labelSm.copyWith(color: AppColor.mutedGray),
            ),
          if (onEdit != null)
            IconButton(
              onPressed: onEdit,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.edit_outlined,
                  size: 18, color: AppColor.outline),
            ),
          if (onDelete != null)
            IconButton(
              onPressed: onDelete,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.delete_outline_rounded,
                  size: 18, color: AppColor.error),
            ),
        ],
      ),
    );
  }
}