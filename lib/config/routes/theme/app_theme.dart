import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:spendly/core/app_color.dart';

/// Light and dark themes built from the Spendly design system.
class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(
        const ColorScheme(
          brightness: Brightness.light,
          primary: AppColor.primary,
          onPrimary: Colors.white,
          primaryContainer: AppColor.primaryContainer,
          onPrimaryContainer: AppColor.primary,
          secondary: AppColor.secondary,
          onSecondary: Colors.white,
          secondaryContainer: AppColor.secondaryContainer,
          error: AppColor.error,
          onError: Colors.white,
          surface: AppColor.surface,
          onSurface: AppColor.inverseSurface,
          outline: AppColor.outline,
          outlineVariant: AppColor.outlineVariant,
        ),
      );

  static ThemeData get dark => _build(
        const ColorScheme(
          brightness: Brightness.dark,
          primary: AppColor.emeraldBrand,
          onPrimary: Colors.white,
          secondary: AppColor.tertiary,
          onSecondary: Colors.white,
          error: AppColor.expense,
          onError: Colors.white,
          surface: AppColor.inverseSurface,
          onSurface: Colors.white,
          outline: AppColor.mutedGray,
          outlineVariant: AppColor.tertiary,
        ),
      );

  static ThemeData _build(ColorScheme scheme) {
    final ThemeData base = ThemeData(useMaterial3: true, colorScheme: scheme);
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: GoogleFonts.instrumentSansTextTheme(base.textTheme),
    );
  }
}