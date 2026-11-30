import 'package:flutter/material.dart';

/// Shared colour tokens observed across the Figma screens.
///
/// Screen-specific shades (e.g. the exam flow's Material-3 palette) live next
/// to their screens; only colours reused across features belong here.
class AppColors {
  AppColors._();

  /// Brand blue — Figma variable `--color-11`.
  static const primary = Color(0xFF1D4DA1);
  static const onPrimary = Colors.white;

  /// Accent blue used by search bars & nav borders.
  static const accent = Color(0xFF4D8DFF);

  static const background = Colors.white;
  static const textPrimary = Color(0xFF000000);
  static const textDark = Color(0xFF1F1F24);

  /// Grey used for labels, secondary text, outlines.
  static const textSecondary = Color(0xFF5B5454);
  static const iconDark = Color(0xFF222222);
  static const duotone = Color(0xFF7E869E);

  static const buttonBorder = Color(0xFFEAF2FF);

  // Brand tints (alpha baked in, as in Figma).
  static const primaryA15 = Color(0x261D4DA1);
  static const primaryA30 = Color(0x4D1D4DA1);
  static const primaryA35 = Color(0x591D4DA1);
  static const primaryA50 = Color(0x801D4DA1);
  static const accentA17 = Color(0x2B4D8DFF);
  static const accentA40 = Color(0x664D8DFF);
  static const accentA42 = Color(0x6B4D8DFF);
  static const searchBorder = Color(0x455B5454);
  static const navLabel = Color(0x80000000);

  // Status
  static const success = Color(0xFF16A34A);
  static const successA30 = Color(0x4D16A34A);
  static const successA50 = Color(0x8016A34A);
  static const danger = Color(0xFFDC2626);
  static const warning = Color(0xFFF59E0B);
}
