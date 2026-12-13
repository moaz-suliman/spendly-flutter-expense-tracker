import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';

class AnalyticsPeriodSelector extends StatelessWidget {
  const AnalyticsPeriodSelector({
    super.key,
    required this.month,
    required this.year,
    required this.years,
    required this.onMonthChanged,
    required this.onYearChanged,
  });

  final int month;
  final int year;
  final List<int> years;
  final ValueChanged<int> onMonthChanged;
  final ValueChanged<int> onYearChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _PillDropdown(
          value: month,
          items: {
            for (int m = 1; m <= 12; m++)
              m: DateFormat('MMMM').format(DateTime(2000, m)),
          },
          onChanged: onMonthChanged,
        ),
        const SizedBox(width: 8),
        _PillDropdown(
          value: year,
          items: {for (final int y in years) y: '$y'},
          onChanged: onYearChanged,
        ),
      ],
    );
  }
}

class _PillDropdown extends StatelessWidget {
  const _PillDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final int value;
  final Map<int, String> items;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColor.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColor.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: value,
          isDense: true,
          dropdownColor: AppColor.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          icon: const Icon(Icons.keyboard_arrow_down_rounded,
              size: 16, color: AppColor.outline),
          style: AppTextStyle.labelMd.copyWith(color: AppColor.inverseSurface),
          items: [
            for (final MapEntry<int, String> entry in items.entries)
              DropdownMenuItem<int>(value: entry.key, child: Text(entry.value)),
          ],
          onChanged: (int? selected) {
            if (selected != null) onChanged(selected);
          },
        ),
      ),
    );
  }
}