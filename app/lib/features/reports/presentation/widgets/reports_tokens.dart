import 'package:flutter/material.dart';

const kRpAsset = 'assets/figma/mentor_reports';
const kRpAvatarMale = '$kRpAsset/avatar_male.png';
const kRpAvatarFemale = '$kRpAsset/avatar_female.png';

// Design tokens (spec: design/specs/mentor_reports.exact.md).
const kRpBrand = Color(0xFF1D4DA1);
const kRpDot = Color(0xFF0066FF);
const kRpDownloadInk = Color(0xFF001849);
const kRpOnSurface = Color(0xFF191C1D);
const kRpOnSurfaceVariant = Color(0xFF424656);
const kRpPrimaryContainer = Color(0xFFDAE2FD);
const kRpPrimaryContainerAlt = Color(0xFFDAE1FF);
const kRpSurfaceLow = Color(0xFFF3F4F5);
const kRpSurfaceHigh = Color(0xFFEDEEEF);
const kRpSuccess = Color(0xFF006645);
const kRpSuccessContainer = Color(0x4D6FFBBE); // #6FFBBE @30%
const kRpSuccessCircle = Color(0x4D4EDEA3); // #4EDEA3 @30%
const kRpError = Color(0xFFBA1A1A);
const kRpErrorContainer = Color(0xFFFFDAD6);
const kRpWarnInk = Color(0xFFB45309);
const kRpWarnDot = Color(0xFFF59E0B);
const kRpWarnChip = Color(0xFFFFFBEB);
const kRpWarnCircle = Color(0xFFFEF3C7);

const kRpShadow = [
  BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 2),
];
const kRpCard = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.all(Radius.circular(12)),
  boxShadow: kRpShadow,
);

/// Attendance threshold (%) — no endpoint exposes it to mentors.
const kRpTarget = 80.0;

TextStyle rpText(
  double size,
  FontWeight w,
  Color c, {
  double? lh,
  double ls = 0,
}) => TextStyle(
  fontFamily: 'Inter',
  fontSize: size,
  fontWeight: w,
  color: c,
  height: lh == null ? null : lh / size,
  letterSpacing: ls,
);
