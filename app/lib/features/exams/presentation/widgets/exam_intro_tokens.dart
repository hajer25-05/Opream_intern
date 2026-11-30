import 'package:flutter/material.dart';

// Design tokens for the exam flow (Figma frame 69:1386).
const introPrimary = Color(0xFF0050CB);
const introPrimaryDeep = Color(0xFF1D4DA1);
const introPrimaryContainer = Color(0xFFDAE2FD);
const introOnPrimaryContainer = Color(0xFF131B2E);
const introOnSurface = Color(0xFF191C1D);
const introOnSurfaceVariant = Color(0xFF424656);
const introTextSecondary = Color(0xFF565E74);
const introTextTertiary = Color(0xFF5C647A);
const introOutlineVariant = Color(0xFFC2C6D8);
const introSurfaceContainer = Color(0xFFEDEEEF);
const introSuccess = Color(0xFF6FFBBE);
const introOnSuccess = Color(0xFF002113);

const introAssets = 'assets/figma/exam_intro';
const introAvatarPlaceholder = '$introAssets/avatar_placeholder.png';

const introCardShadow = [
  BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 1),
];
const introSoftShadow = [
  BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 2),
];

String introFmtNum(num v) =>
    v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);
