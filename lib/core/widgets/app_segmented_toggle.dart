import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';

class AppSegment {
  const AppSegment({required this.label, this.icon, this.activeColor});

  final String label;
  final IconData? icon;

  /// When set, the selected segment is filled with this color (white text).
  final Color? activeColor;
}

class AppSegmentedToggle extends StatelessWidget {
  const AppSegmentedToggle({
    super.key,
    required this.segments,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<AppSegment> segments;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColor.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (int i = 0; i < segments.length; i++)
            Expanded(
              child: _SegmentButton(
                segment: segments[i],
                selected: i == selectedIndex,
                onTap: () => onChanged(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.segment,
    required this.selected,
    required this.onTap,
  });

  final AppSegment segment;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool filled = selected && segment.activeColor != null;
    final Color background = !selected
        ? Colors.transparent
        : (segment.activeColor ?? AppColor.surfaceContainerLowest);
    final Color foreground = filled
        ? Colors.white
        : (selected ? AppColor.inverseSurface : AppColor.outline);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (segment.icon != null) ...[
              Icon(segment.icon, size: 16, color: foreground),
              const SizedBox(width: 6),
            ],
            Text(
              segment.label,
              style: AppTextStyle.labelLg.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}