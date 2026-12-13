import 'package:flutter/material.dart';
import 'package:spendly/config/routes/app_routes.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';

/// Avatar, greeting, app name and the notifications button.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.userName});

  final String userName;

  String _greeting() {
    final int hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final String trimmed = userName.trim();
    final String firstName =
        trimmed.isEmpty ? '' : trimmed.split(RegExp(r'\s+')).first;
    final String initial =
        firstName.isEmpty ? '?' : firstName.characters.first.toUpperCase();
    final String greeting =
        firstName.isEmpty ? _greeting() : '${_greeting()}, $firstName';

    return Row(
      children: [
        InkWell(
          onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
          customBorder: const CircleBorder(),
          child: CircleAvatar(
            radius: 22,
            backgroundColor: AppColor.primaryContainer,
            child: Text(
              initial,
              style: AppTextStyle.titleMd.copyWith(color: AppColor.primary),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.bodySm.copyWith(color: AppColor.outline),
              ),
              Text(
                'Spendly',
                style: AppTextStyle.titleLg
                    .copyWith(color: AppColor.inverseSurface),
              ),
            ],
          ),
        ),
        _buildNotificationsButton(),
      ],
    );
  }

  Widget _buildNotificationsButton() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: AppColor.surfaceContainerLowest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColor.outlineVariant),
          ),
          child: InkWell(
            // TODO: open notifications when the feature exists.
            onTap: () {},
            borderRadius: BorderRadius.circular(12),
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                Icons.notifications_none_rounded,
                size: 22,
                color: AppColor.inverseSurface,
              ),
            ),
          ),
        ),
        Positioned(
          top: 10,
          right: 11,
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColor.expense,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}