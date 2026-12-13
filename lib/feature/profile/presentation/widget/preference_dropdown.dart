import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';

class PreferenceDropdown extends StatelessWidget {
  const PreferenceDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String value;

  /// Maps the stored value to the label shown to the user.
  final Map<String, String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColor.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          dropdownColor: AppColor.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          icon: const Icon(Icons.keyboard_arrow_down_rounded,
              size: 16, color: AppColor.outline),
          style: AppTextStyle.labelMd.copyWith(color: AppColor.inverseSurface),
          items: [
            for (final MapEntry<String, String> entry in items.entries)
              DropdownMenuItem<String>(
                value: entry.key,
                child: Text(entry.value),
              ),
          ],
          onChanged: (String? selected) {
            if (selected != null) onChanged(selected);
          },
        ),
      ),
    );
  }
}