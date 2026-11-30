import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Selectable filter chip. Defaults are the internships filter chip: 25 px
/// high, radius 20, `primaryA15` fill (`primaryA35` when selected), 1px
/// border, 14px label (500 + primary when selected).
///
/// Parameters also cover the mentor-students chip (solid fill + shadow,
/// 26 px high, optional leading widget and count badge).
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.width,
    this.height = 25,
    this.radius = 20,
    this.horizontalPadding = 0,
    this.fillColor = AppColors.primaryA15,
    this.selectedFillColor = AppColors.primaryA35,
    this.borderColor = const Color(0x4F1D4DA1),
    this.selectedBorderColor = AppColors.primary,
    this.textColor = AppColors.textSecondary,
    this.selectedTextColor = AppColors.primary,
    this.fontSize = 14,
    this.fontWeight = FontWeight.w400,
    this.selectedFontWeight = FontWeight.w500,
    this.lineHeight,
    this.shadow,
    this.leading,
    this.count,
    this.countFillColor = AppColors.primaryA15,
    this.selectedCountFillColor = const Color(0x40FFFFFF),
    this.countTextColor = AppColors.textSecondary,
    this.selectedCountTextColor = Colors.white,
    this.fitText = true,
    this.animate = true,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Fixed width (label scales down to fit when [fitText]); null = hug content.
  final double? width;
  final double height;
  final double radius;
  final double horizontalPadding;
  final Color fillColor;
  final Color selectedFillColor;

  /// Null = no border in the unselected state.
  final Color? borderColor;
  final Color? selectedBorderColor;
  final Color textColor;
  final Color selectedTextColor;
  final double fontSize;
  final FontWeight fontWeight;
  final FontWeight selectedFontWeight;
  final double? lineHeight;
  final List<BoxShadow>? shadow;
  final Widget? leading;
  final int? count;
  final Color countFillColor;
  final Color selectedCountFillColor;
  final Color countTextColor;
  final Color selectedCountTextColor;

  /// Wrap the label in a scale-down [FittedBox] (needs a fixed [width]).
  final bool fitText;

  /// Animate fill/border changes over 150 ms.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(
      fontSize: fontSize,
      fontWeight: selected ? selectedFontWeight : fontWeight,
      color: selected ? selectedTextColor : textColor,
      height: lineHeight,
    );
    Widget text = Text(label, maxLines: 1, style: textStyle);
    if (fitText && width != null) {
      text = FittedBox(fit: BoxFit.scaleDown, child: text);
    }

    final Widget content = (leading == null && count == null)
        ? text
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 6)],
              text,
              if (count != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: selected ? selectedCountFillColor : countFillColor,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: fontSize - 1,
                      fontWeight: FontWeight.w500,
                      color: selected ? selectedCountTextColor : countTextColor,
                      height: lineHeight,
                    ),
                  ),
                ),
              ],
            ],
          );

    final border = selected ? selectedBorderColor : borderColor;
    final decoration = BoxDecoration(
      color: selected ? selectedFillColor : fillColor,
      borderRadius: BorderRadius.circular(radius),
      border: border == null ? null : Border.all(color: border),
      boxShadow: shadow,
    );
    final padding = EdgeInsets.symmetric(horizontal: horizontalPadding);

    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: animate
            ? AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                height: height,
                width: width,
                padding: padding,
                alignment: Alignment.center,
                decoration: decoration,
                child: content,
              )
            : Container(
                height: height,
                width: width,
                padding: padding,
                alignment: Alignment.center,
                decoration: decoration,
                child: content,
              ),
      ),
    );
  }
}
