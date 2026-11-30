import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Text (tertiary) button: no fill or border, just a coloured label with an
/// optional leading icon. Wraps [TextButton] so it keeps the standard
/// ripple/target size; every visual value is a parameter.
class AppTextButton extends StatelessWidget {
  const AppTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppColors.primary,
    this.fontSize = 14,
    this.fontWeight = FontWeight.w600,
    this.icon,
    this.padding,
    this.minimumSize,
    this.tapTargetSize,
    this.alignment,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final double fontSize;
  final FontWeight fontWeight;
  final Widget? icon;
  final EdgeInsetsGeometry? padding;
  final Size? minimumSize;
  final MaterialTapTargetSize? tapTargetSize;
  final AlignmentGeometry? alignment;

  @override
  Widget build(BuildContext context) {
    final style = TextButton.styleFrom(
      foregroundColor: color,
      padding: padding,
      minimumSize: minimumSize,
      tapTargetSize: tapTargetSize,
      alignment: alignment,
      textStyle: TextStyle(fontSize: fontSize, fontWeight: fontWeight),
    );
    final text = Text(label);
    return icon == null
        ? TextButton(onPressed: onPressed, style: style, child: text)
        : TextButton.icon(
            onPressed: onPressed,
            style: style,
            icon: icon!,
            label: text,
          );
  }
}
