import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Tokens (exact Figma values, node 76:8201).
// ---------------------------------------------------------------------------
const msInk = Color(0xFF191C1D);
const msMuted = Color(0xFF424656);
const msBlue = Color(0xFF0050CB);
const msChipBg = Color(0xFFDAE2FD);
const msOnChip = Color(0xFF131B2E);
const msContainer = Color(0xFFDAE1FF);
const msOnContainer = Color(0xFF003FA4);
const msGrey1 = Color(0xFFE7E8E9);
const msGrey2 = Color(0xFFEDEEEF);
const msGrey3 = Color(0xFFF3F4F5);
const msTodayBlue = Color(0xFF1D4DA1);
const msPinkPill = Color(0xFFFFDAD6);
const msDanger = Color(0xFFBA1A1A);
const msAttentionBg = Color(0x99FFDAD6); // #FFDAD6 @ 60%
const msMint = Color(0xFF6FFBBE);
const msPastDot = Color(0xFFBEC6E0);
const msGreen = Color(0xFF006645);

const msA = 'assets/figma/mentor_sessions';
const msMaleAvatar = '$msA/avatar_male.png';
const msFemaleAvatar = '$msA/avatar_female.png';
const msBell = '$msA/bell.svg';

/// Inter text style. [lh] is the Figma fixed line height in px; without it the
/// intrinsic Inter line height (~1.21) is used. Leading is split evenly above
/// and below the glyphs, as Figma does.
TextStyle msT(
  double size,
  FontWeight w,
  Color c, {
  double? lh,
  double? height,
  double spacing = 0,
}) => TextStyle(
  fontSize: size,
  fontWeight: w,
  color: c,
  height: lh != null ? lh / size : (height ?? 1.21),
  letterSpacing: spacing,
  leadingDistribution: TextLeadingDistribution.even,
);

/// `#000` 5% (0,1) blur 2 — week card, selected tab, availability, item cards.
const msShadow5 = [
  BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1)),
];

/// Tailwind shadow-md — today card.
const msShadowMd = [
  BoxShadow(
    color: Color(0x1A000000),
    blurRadius: 4,
    spreadRadius: -2,
    offset: Offset(0, 2),
  ),
  BoxShadow(
    color: Color(0x1A000000),
    blurRadius: 6,
    spreadRadius: -1,
    offset: Offset(0, 4),
  ),
];

/// Primary-tinted two-layer shadow (selected day 20%, Join Call 25%).
List<BoxShadow> msBlueShadow(int alpha) => [
  BoxShadow(
    color: msBlue.withAlpha(alpha),
    blurRadius: 4,
    spreadRadius: -2,
    offset: const Offset(0, 2),
  ),
  BoxShadow(
    color: msBlue.withAlpha(alpha),
    blurRadius: 6,
    spreadRadius: -1,
    offset: const Offset(0, 4),
  ),
];
