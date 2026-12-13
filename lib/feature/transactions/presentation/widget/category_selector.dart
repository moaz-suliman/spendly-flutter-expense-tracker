import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/utils/category_icons.dart';
import 'package:spendly/data/models/category_model.dart';

class CategorySelector extends StatelessWidget {
  const CategorySelector({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
    this.errorText,
  });

  final List<CategoryModel> categories;
  final String? selectedId;
  final ValueChanged<CategoryModel> onSelected;
  final String? errorText;

  static const double _gap = 8;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double chipWidth = (constraints.maxWidth - _gap) / 2;
            return Wrap(
              spacing: _gap,
              runSpacing: _gap,
              children: [
                for (final CategoryModel category in categories)
                  SizedBox(
                    width: chipWidth,
                    child: _CategoryChip(
                      category: category,
                      selected: category.id == selectedId,
                      onTap: () => onSelected(category),
                    ),
                  ),
              ],
            );
          },
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              errorText!,
              style: AppTextStyle.bodySm.copyWith(color: AppColor.error),
            ),
          ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final CategoryModel category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColor.primaryContainer : AppColor.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? AppColor.primary : AppColor.outlineVariant,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Row(
            children: [
              Icon(
                iconForIdentifier(category.icon),
                size: 16,
                color: selected ? AppColor.primary : AppColor.outline,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  category.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.labelMd.copyWith(
                    color: selected
                        ? AppColor.primary
                        : AppColor.inverseSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}