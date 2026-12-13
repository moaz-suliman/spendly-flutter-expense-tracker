import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';

/// Shows a confirmation dialog. Returns true only if the user confirms.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Delete',
}) async {
  final bool? result = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        backgroundColor: AppColor.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          title,
          style: AppTextStyle.titleLg.copyWith(color: AppColor.inverseSurface),
        ),
        content: Text(
          message,
          style: AppTextStyle.bodyMd.copyWith(color: AppColor.outline),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              'Cancel',
              style: AppTextStyle.labelLg.copyWith(color: AppColor.outline),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              confirmLabel,
              style: AppTextStyle.labelLg.copyWith(color: AppColor.error),
            ),
          ),
        ],
      );
    },
  );
  return result ?? false;
}