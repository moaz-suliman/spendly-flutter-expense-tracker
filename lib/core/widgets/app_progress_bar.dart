import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';

/// Rounded progress bar. [value] is 0..1 (values above 1 are clamped).
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    this.color = AppColor.primary,
    this.trackColor = AppColor.surfaceContainer,
    this.height = 8,
  });

  final double value;
  final Color color;
  final Color trackColor;
  final double height;

  /// [percent] is 0..100+ (e.g. 90 for 90%).
  static Color colorForPercent(double percent) {
    if (percent >= 100) return AppColor.error;
    if (percent >= 80) return AppColor.warningAccent;
    return AppColor.primary;
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: height,
        color: color,
        backgroundColor: trackColor,
      ),
    );
  }
}