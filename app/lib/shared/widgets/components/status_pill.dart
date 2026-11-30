import 'package:flutter/material.dart';

/// Status pill: tinted fill + 1px border + coloured label (applications,
/// exams, attendance). Defaults are the Figma 87 x 16, radius 8 pill.
///
/// With [insideStroke] the border is a foreground decoration so it does not
/// inset the label (applications list); otherwise it is a normal box border.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.fillColor,
    required this.borderColor,
    required this.textColor,
    this.height = 16,
    this.minWidth = 87,
    this.radius = 8,
    this.horizontalPadding = 10,
    this.fontSize = 12,
    this.fontWeight = FontWeight.w400,
    this.lineHeight = 1.0,
    this.insideStroke = false,
    this.centered = true,
  });

  final String label;
  final Color fillColor;
  final Color borderColor;
  final Color textColor;
  final double height;
  final double minWidth;
  final double radius;
  final double horizontalPadding;
  final double fontSize;
  final FontWeight fontWeight;

  /// Text line-height multiplier (null = font default).
  final double? lineHeight;
  final bool insideStroke;

  /// Centre the label vertically in the pill (applies when not [insideStroke]).
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return Container(
      height: height,
      constraints: BoxConstraints(minWidth: minWidth),
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      alignment: centered && !insideStroke ? Alignment.center : null,
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: r,
        border: insideStroke ? null : Border.all(color: borderColor),
      ),
      foregroundDecoration: insideStroke
          ? BoxDecoration(
              border: Border.all(color: borderColor),
              borderRadius: r,
            )
          : null,
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          height: lineHeight,
          color: textColor,
        ),
      ),
    );
  }
}
