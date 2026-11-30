import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../figma_icon.dart';

/// Editable pill search bar (internships list, mentor students): 35 px high,
/// radius 20, `accentA17` fill, 1px `searchBorder`, leading search glyph, an
/// optional [trailing] widget (e.g. a sort button).
///
/// For the non-editable "tap to open search" variant use `SearchEntry`.
class AppSearchBar extends StatelessWidget {
  const AppSearchBar({
    super.key,
    required this.controller,
    required this.iconAsset,
    this.onChanged,
    this.onSubmitted,
    this.hintText = 'Search…',
    this.trailing,
    this.height = 35,
    this.radius = 20,
    this.fillColor = AppColors.accentA17,
    this.borderColor = AppColors.searchBorder,
    this.hintColor = AppColors.accentA42,
    this.textColor = AppColors.textPrimary,
    this.cursorColor = AppColors.primary,
    this.fontSize = 14,
    this.fontWeight = FontWeight.w400,
    this.startInset = 9,
    this.iconSize = 24,
    this.iconGap = 3,
    this.endInset = 0,
    this.outerPadding = const EdgeInsetsDirectional.only(start: 16, end: 24),
    this.fontFamily,
  });

  final TextEditingController controller;

  /// Figma search glyph asset path.
  final String iconAsset;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String hintText;
  final Widget? trailing;
  final double height;
  final double radius;
  final Color fillColor;
  final Color borderColor;
  final Color hintColor;
  final Color textColor;
  final Color cursorColor;
  final double fontSize;
  final FontWeight fontWeight;

  /// Space before the glyph.
  final double startInset;
  final double iconSize;

  /// Space between glyph and text.
  final double iconGap;

  /// Space after the text (when there is no [trailing]).
  final double endInset;

  /// Space around the whole bar.
  final EdgeInsetsGeometry outerPadding;
  final String? fontFamily;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: outerPadding,
      child: Container(
        height: height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            SizedBox(width: startInset),
            FigmaIcon(iconAsset, width: iconSize, height: iconSize),
            SizedBox(width: iconGap),
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                onSubmitted: onSubmitted,
                textInputAction: TextInputAction.search,
                cursorColor: cursorColor,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: fontWeight,
                  color: textColor,
                  fontFamily: fontFamily,
                ),
                decoration: InputDecoration(
                  hintText: hintText,
                  hintStyle: TextStyle(
                    fontSize: fontSize,
                    fontWeight: fontWeight,
                    color: hintColor,
                    fontFamily: fontFamily,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  isCollapsed: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            if (trailing != null) trailing! else SizedBox(width: endInset),
          ],
        ),
      ),
    );
  }
}
