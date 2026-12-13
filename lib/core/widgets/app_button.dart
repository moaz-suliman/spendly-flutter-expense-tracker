import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';

enum AppButtonVariant { primary, destructive, destructiveOutlined }

/// Full-width button used across the whole app.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.variant = AppButtonVariant.primary,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final AppButtonVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null && !isLoading;
    final bool outlined = variant == AppButtonVariant.destructiveOutlined;
    final Color baseColor =
        variant == AppButtonVariant.primary ? AppColor.primary : AppColor.error;
    final Color foreground = outlined ? AppColor.error : Colors.white;
    final RoundedRectangleBorder shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );

    final Widget content = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18),
                const SizedBox(width: 8),
              ],
              Text(label),
            ],
          );

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: outlined
          ? OutlinedButton(
              onPressed: enabled ? onPressed : null,
              style: OutlinedButton.styleFrom(
                foregroundColor: foreground,
                side: BorderSide(
                  color: enabled
                      ? baseColor
                      : baseColor.withValues(alpha: 0.45),
                ),
                textStyle: AppTextStyle.labelLg,
                shape: shape,
              ),
              child: content,
            )
          : FilledButton(
              onPressed: enabled ? onPressed : null,
              style: FilledButton.styleFrom(
                backgroundColor: baseColor,
                foregroundColor: foreground,
                disabledBackgroundColor: baseColor.withValues(alpha: 0.45),
                disabledForegroundColor: Colors.white,
                textStyle: AppTextStyle.labelLg,
                shape: shape,
              ),
              child: content,
            ),
    );
  }
}