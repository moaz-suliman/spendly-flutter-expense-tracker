import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';

class TransactionDateField extends StatelessWidget {
  const TransactionDateField({
    super.key,
    required this.date,
    required this.onChanged,
  });

  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pick(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date',
          style: AppTextStyle.labelMd.copyWith(color: AppColor.inverseSurface),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () => _pick(context),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: AppColor.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColor.outlineVariant),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    DateFormat('MM/dd/yyyy').format(date),
                    style: AppTextStyle.bodyMd
                        .copyWith(color: AppColor.inverseSurface),
                  ),
                ),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: AppColor.outline,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}