import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Small read-only tag chip (work mode / employment / track tags on cards).
/// Default: 15 px high, min width 60, radius 20, `primaryA30` fill with a
/// `primaryA50` border. The label style is supplied by the caller.
class TagChip extends StatelessWidget {
  const TagChip({
    super.key,
    required this.label,
    required this.style,
    this.height = 15,
    this.minWidth = 60,
    this.radius = 20,
    this.horizontalPadding = 7,
    this.fillColor = AppColors.primaryA30,
    this.borderColor = AppColors.primaryA50,
    this.alignment = Alignment.center,
    this.overflow,
  });

  final String label;
  final TextStyle style;
  final double height;
  final double minWidth;
  final double radius;
  final double horizontalPadding;
  final Color fillColor;
  final Color? borderColor;

  /// Label position when the chip is wider than the text (minWidth).
  final AlignmentGeometry alignment;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      constraints: BoxConstraints(minWidth: minWidth),
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(radius),
        border: borderColor == null ? null : Border.all(color: borderColor!),
      ),
      child: Align(
        alignment: alignment,
        widthFactor: 1,
        child: Text(label, maxLines: 1, overflow: overflow, style: style),
      ),
    );
  }
}
