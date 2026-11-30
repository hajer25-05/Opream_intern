import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Outlined (secondary) button: transparent fill, 1px [borderColor] outline,
/// [color] label. Defaults mirror `AppPrimaryButton` geometry (53 / radius 10).
class AppOutlinedButton extends StatelessWidget {
  const AppOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.height = 53,
    this.radius = 10,
    this.expand = true,
    this.color = AppColors.primary,
    this.borderColor,
    this.backgroundColor = Colors.transparent,
    this.icon,
    this.iconGap = 8,
    this.fontSize = 16,
    this.fontWeight = FontWeight.w600,
    this.lineHeight,
    this.horizontalPadding = 16,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final double height;
  final double radius;
  final bool expand;

  /// Label / icon / spinner colour.
  final Color color;

  /// Outline colour; defaults to [color].
  final Color? borderColor;
  final Color backgroundColor;
  final Widget? icon;
  final double iconGap;
  final double fontSize;
  final FontWeight fontWeight;
  final double? lineHeight;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null && !loading;
    final fg = disabled ? color.withValues(alpha: 0.4) : color;
    final line = disabled
        ? (borderColor ?? color).withValues(alpha: 0.4)
        : (borderColor ?? color);
    final text = Text(
      label,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: fg,
        height: lineHeight,
      ),
    );
    final Widget content = loading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: color),
          )
        : (icon == null
              ? text
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconTheme(
                      data: IconThemeData(color: fg),
                      child: icon!,
                    ),
                    SizedBox(width: iconGap),
                    Flexible(child: text),
                  ],
                ));
    final button = Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: loading ? null : onPressed,
        child: SizedBox(
          height: height,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Center(widthFactor: expand ? null : 1, child: content),
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      enabled: onPressed != null && !loading,
      child: expand ? SizedBox(width: double.infinity, child: button) : button,
    );
  }
}
