import 'package:flutter/material.dart';

import '../../../../../core/theme/app_theme.dart';

const examQuestionAsset = 'assets/figma/exam_question';
const examSubmitAsset = 'assets/figma/exam_submit';

/// Colour tokens of the exam flow (design/specs/exam_question.exact.md,
/// exam_submit.exact.md §9).
abstract final class ExamTokens {
  static const primary = Color(0xFF1D4DA1);
  static const primaryBright = Color(0xFF0050CB);
  static const onPrimary = Color(0xFFF8F7FF);
  static const primaryContainer = Color(0xFFDAE1FF);
  static const tint = Color(0xFFDAE2FD);
  static const onPrimaryContainer = Color(0xFF001849);
  static const text = Color(0xFF191C1D);
  static const textSecondary = Color(0xFF424656);
  static const textMuted = Color(0xFF565E74);
  static const outline = Color(0xFF727687);
  static const surfaceLow = Color(0xFFF3F4F5);
  static const surfaceMid = Color(0xFFEDEEEF);
  static const surfaceHigh = Color(0xFFE1E3E4);
  static const surfaceUrgent = Color(0xFFE7E8E9);
  static const header = Color(0xD9F8F9FA);
  static const error = Color(0xFFBA1A1A);
  static const errorContainer = Color(0xFFFFDAD6);
  static const success = Color(0xFF006645);
  static const successContainer = Color(0xFF6FFBBE);
  static const warning = Color(0xFFF59E0B);
  static const codeBg = Color(0xFF2E3132);
  static const codeText = Color(0xFFF0F1F2);
}

/// `0 1 2 0 #0000000D` — card, tiles, badges, review button.
const examShadowSm = [
  BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 2),
];

/// `0 1 1 0 #0000000D` — canonical selected option (70:1900).
const examShadowXs = [
  BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 1),
];

/// `0 2 4 -2 #0000001A, 0 4 6 -1 #0000001A` — primary buttons.
const examButtonShadow = [
  BoxShadow(
    color: Color(0x1A000000),
    offset: Offset(0, 2),
    blurRadius: 4,
    spreadRadius: -2,
  ),
  BoxShadow(
    color: Color(0x1A000000),
    offset: Offset(0, 4),
    blurRadius: 6,
    spreadRadius: -1,
  ),
];

TextStyle examInter(
  double size,
  FontWeight weight,
  Color color, {
  double? height,
  double? ls,
  FontStyle? style,
}) => TextStyle(
  fontFamily: 'Inter',
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height == null ? null : height / size,
  letterSpacing: ls,
  fontStyle: style,
);

/// Liberation Mono in the design → bundled JetBrains Mono.
TextStyle examMono(
  double size,
  Color color, {
  double? height,
  FontWeight weight = FontWeight.w400,
  double? ls,
}) => TextStyle(
  fontFamily: AppTheme.monoFamily,
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height == null ? null : height / size,
  letterSpacing: ls,
  // JetBrains Mono ships ligatures ("=>" renders as an arrow); show code verbatim.
  fontFeatures: const [
    FontFeature.disable('calt'),
    FontFeature.disable('liga'),
  ],
);
