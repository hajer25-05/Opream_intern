import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../figma_icon.dart';

/// Non-editable search bar that just opens the search screen when tapped
/// (student home, mentor home). Same geometry as `AppSearchBar`.
class SearchEntry extends StatelessWidget {
  const SearchEntry({
    super.key,
    required this.iconAsset,
    required this.hintText,
    required this.onTap,
    this.semanticLabel,
    this.height = 35,
    this.radius = 20,
    this.fillColor = AppColors.accentA17,
    this.borderColor = AppColors.searchBorder,
    this.hintStyle = const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: AppColors.accentA42,
    ),
    this.startInset = 9,
    this.iconSize = 24,
    this.iconGap = 6,
    this.outerPadding = const EdgeInsetsDirectional.only(start: 16, end: 37),
    this.stadium = false,
  });

  final String iconAsset;
  final String hintText;
  final VoidCallback onTap;
  final String? semanticLabel;
  final double height;
  final double radius;
  final Color fillColor;
  final Color borderColor;
  final TextStyle hintStyle;
  final double startInset;
  final double iconSize;
  final double iconGap;
  final EdgeInsetsGeometry outerPadding;

  /// Use a [StadiumBorder] instead of the rounded rectangle ([radius] ignored).
  final bool stadium;

  @override
  Widget build(BuildContext context) {
    final side = BorderSide(color: borderColor);
    final ShapeBorder shape = stadium
        ? StadiumBorder(side: side)
        : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
            side: side,
          );
    return Padding(
      padding: outerPadding,
      child: Semantics(
        button: true,
        label: semanticLabel ?? hintText,
        child: Material(
          color: fillColor,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: height,
              child: Row(
                children: [
                  SizedBox(width: startInset),
                  FigmaIcon(iconAsset, width: iconSize, height: iconSize),
                  SizedBox(width: iconGap),
                  Expanded(
                    child: Text(
                      hintText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: hintStyle,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
