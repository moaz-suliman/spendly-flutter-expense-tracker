import 'package:flutter/material.dart';

/// Single source of truth for all Spendly design-system colors.
class AppColor {
  AppColor._();

  // ── Brand / Core ──────────────────────────────────────────────
  static const Color primary = Color(0xFF006A42);
  static const Color primaryContainer = Color(0xFFE6F6EE);
  static const Color secondary = Color(0xFF172B4D);
  static const Color secondaryContainer = Color(0xFFE6EEFF);
  static const Color tertiary = Color(0xFF4C5E83);
  static const Color emeraldBrand = Color(0xFF16A36A);
  static const Color navyBrand = Color(0xFF172B4D);

  // ── Surfaces ──────────────────────────────────────────────────
  static const Color background = Color(0xFFF7F9FC);
  static const Color surface = Color(0xFFF7F9FC);
  static const Color surfaceVariant = Color(0xFFE8EEF6);
  static const Color surfaceContainer = Color(0xFFE8EEF6);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFEFF3F8);
  static const Color surfaceContainerHigh = Color(0xFFDFE7F2);
  static const Color surfaceContainerHighest = Color(0xFFD6E0F0);
  static const Color inverseSurface = Color(0xFF182230);

  // ── Outlines / Neutrals ───────────────────────────────────────
  static const Color outline = Color(0xFF6E7889);
  static const Color outlineVariant = Color(0xFFD9E1EC);
  static const Color mutedGray = Color(0xFF8A94A6);

  // ── Status ────────────────────────────────────────────────────
  static const Color error = Color(0xFFB5242F);
  static const Color errorContainer = Color(0xFFFFEDEB);
  static const Color warning = Color(0xFF855300);
  static const Color warningAccent = Color(0xFFF59E0B);
  static const Color warningContainer = Color(0xFFFFEEDE);

  // ── Financial ─────────────────────────────────────────────────
  static const Color income = Color(0xFF16A36A);
  static const Color expense = Color(0xFFE5484D);
}