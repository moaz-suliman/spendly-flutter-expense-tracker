import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/widgets/app_card.dart';

class ProfileUserCard extends StatelessWidget {
  const ProfileUserCard({
    super.key,
    required this.fullName,
    required this.email,
    required this.onEdit,
  });

  final String fullName;
  final String email;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final String initial =
        fullName.trim().isEmpty ? '?' : fullName.trim().characters.first.toUpperCase();

    return AppCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: AppColor.primaryContainer,
            child: Text(
              initial,
              style: AppTextStyle.titleLg.copyWith(color: AppColor.primary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.titleMd
                      .copyWith(color: AppColor.inverseSurface),
                ),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.bodySm.copyWith(color: AppColor.outline),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: onEdit,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColor.inverseSurface,
              side: const BorderSide(color: AppColor.outlineVariant),
              textStyle: AppTextStyle.labelMd,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }
}