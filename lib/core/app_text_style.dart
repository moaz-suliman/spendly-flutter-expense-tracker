import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography scale from the Spendly design system.
/// height = lineHeight / fontSize.
class AppTextStyle {
  AppTextStyle._();

  // ── Red Hat Text (headings) ───────────────────────────────────
  static final TextStyle displayLg = GoogleFonts.redHatText(
    fontSize: 36,
    height: 42 / 36,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );

  static final TextStyle headlineLg = GoogleFonts.redHatText(
    fontSize: 24,
    height: 30 / 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.25,
  );

  static final TextStyle headlineMd = GoogleFonts.redHatText(
    fontSize: 20,
    height: 26 / 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.15,
  );

  static final TextStyle titleLg = GoogleFonts.redHatText(
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  // ── Instrument Sans (body, titles, labels) ────────────────────
  static final TextStyle titleMd = GoogleFonts.instrumentSans(
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static final TextStyle bodyLg = GoogleFonts.instrumentSans(
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  static final TextStyle bodyMd = GoogleFonts.instrumentSans(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  static final TextStyle bodySm = GoogleFonts.instrumentSans(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.1,
  );

  static final TextStyle labelLg = GoogleFonts.instrumentSans(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );

  static final TextStyle labelMd = GoogleFonts.instrumentSans(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );

  static final TextStyle labelSm = GoogleFonts.instrumentSans(
    fontSize: 11,
    height: 14 / 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );

  // ── Red Hat Mono (amounts / numbers) ──────────────────────────
  static final TextStyle monoMd = GoogleFonts.redHatMono(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
  );
}