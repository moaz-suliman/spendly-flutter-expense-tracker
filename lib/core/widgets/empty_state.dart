import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';

/// Shown when a list has no data.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox_outlined,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColor.mutedGray),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style:
                  AppTextStyle.titleMd.copyWith(color: AppColor.inverseSurface),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyle.bodyMd.copyWith(color: AppColor.outline),
            ),
          ],
        ),
      ),
    );
  }
}