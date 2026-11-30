import 'package:flutter/material.dart';

// Design tokens (exact values: design/specs/mentor_student_details.exact.md).
const sdPrimary = Color(0xFF1D4DA1);
const sdPrimaryContainer = Color(0xFFDAE2FD);
const sdOnPrimaryContainer = Color(0xFF131B2E);
const sdOnSurface = Color(0xFF191C1D);
const sdSecondary = Color(0xFF565E74);
const sdOnSurfaceVariant = Color(0xFF424656);
const sdOutline = Color(0xFF727687);
const sdSuccess = Color(0xFF006645);
const sdSuccessFill = Color(0xFF008259);
const sdTrack = Color(0xFFE1E3E4);
const sdSurfaceLow = Color(0xFFF3F4F5);
const sdSurfaceLowest = Color(0xFFF8F9FA);
const sdSurfaceHigh = Color(0xFFE7E8E9);
const sdError = Color(0xFFBA1A1A);
const sdErrorContainer = Color(0xFFFFDAD6);
const sdSuccessContainer = Color(0xFFD6F2E4);

const sdAssets = 'assets/figma/mentor_student_details';

/// Section gap used between every block of the page (exact.md §0).
const sdGap = 12.0;

const sdCardShadow = BoxShadow(
  color: Color(0x0D000000),
  offset: Offset(0, 1),
  blurRadius: 2,
);

const sdCardDecoration = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.all(Radius.circular(12)),
  boxShadow: [sdCardShadow],
);

TextStyle sdText(double size, FontWeight w, Color c, {double? height}) =>
    TextStyle(
      fontFamily: 'Inter',
      fontSize: size,
      fontWeight: w,
      color: c,
      height: height,
      letterSpacing: 0,
    );

String sdNum(num v) =>
    v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

/// Width of [text] laid out on one line with [style], honouring text scaling.
double sdTextWidth(BuildContext context, String text, TextStyle style) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final w = tp.width;
  tp.dispose();
  return w;
}
