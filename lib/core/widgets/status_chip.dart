import 'package:flutter/material.dart';
import 'package:spendly/core/app_text_style.dart';

/// Small rounded badge with optional leading icon.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.text,
    required this.textColor,
    required this.backgroundColor,
    this.icon,
  });

  final String text;
  final Color textColor;
  final Color backgroundColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(text, style: AppTextStyle.labelSm.copyWith(color: textColor)),
        ],
      ),
    );
  }
}