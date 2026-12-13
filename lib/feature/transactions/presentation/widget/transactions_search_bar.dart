import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';

/// Search field for the Transactions list.
class TransactionsSearchBar extends StatelessWidget {
  const TransactionsSearchBar({super.key, required this.onChanged});

  final ValueChanged<String> onChanged;

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: AppTextStyle.bodyMd.copyWith(color: AppColor.inverseSurface),
      decoration: InputDecoration(
        hintText: 'Search merchant or category',
        hintStyle: AppTextStyle.bodyMd.copyWith(color: AppColor.mutedGray),
        filled: true,
        fillColor: AppColor.surfaceContainerLowest,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        prefixIcon:
            const Icon(Icons.search_rounded, size: 20, color: AppColor.outline),
        enabledBorder: _border(AppColor.outlineVariant),
        focusedBorder: _border(AppColor.primary),
      ),
    );
  }
}