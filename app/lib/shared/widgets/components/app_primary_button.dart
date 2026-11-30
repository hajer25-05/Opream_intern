import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Filled (primary) button. Defaults are the Figma auth/CTA button: 53 px
/// high, radius 10, `#1D4DA1` fill, 1px `#EAF2FF` border, 16/600 white label.
///
/// Built from `Material` + `InkWell` (like the login/activate buttons). While
/// [loading] the label is replaced by a spinner and taps are ignored but the
/// fill stays [backgroundColor]. With `onPressed == null` (and not loading)
/// the button shows [disabledBackgroundColor] / [disabledForegroundColor].
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.height = 53,
    this.radius = 10,
    this.expand = true,
    this.backgroundColor = AppColors.primary,
    this.foregroundColor = Colors.white,
    this.borderColor = AppColors.buttonBorder,
    this.disabledBackgroundColor,
    this.disabledForegroundColor,
    this.icon,
    this.iconGap = 8,
    this.fontSize = 16,
    this.fontWeight = FontWeight.w600,
    this.lineHeight = 1.21,
    this.horizontalPadding = 16,
    this.spinnerSize = 20,
    this.spinnerStrokeWidth = 2.2,
    this.progress,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final double height;
  final double radius;

  /// Fill the available width (true) or shrink to the content (false).
  final bool expand;
  final Color backgroundColor;
  final Color foregroundColor;

  /// 1px outline; null for no border.
  final Color? borderColor;
  final Color? disabledBackgroundColor;
  final Color? disabledForegroundColor;

  /// Optional leading icon widget (shown next to the label when not loading).
  final Widget? icon;
  final double iconGap;
  final double fontSize;
  final FontWeight fontWeight;
  final double? lineHeight;
  final double horizontalPadding;
  final double spinnerSize;
  final double spinnerStrokeWidth;

  /// Determinate spinner value (0..1) while loading; null = indeterminate.
  final double? progress;
  final String? semanticLabel;

  bool get _disabled => onPressed == null && !loading;

  @override
  Widget build(BuildContext context) {
    final bg = _disabled
        ? (disabledBackgroundColor ?? backgroundColor.withValues(alpha: 0.4))
        : backgroundColor;
    final fg = _disabled
        ? (disabledForegroundColor ?? foregroundColor)
        : foregroundColor;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: borderColor == null
          ? BorderSide.none
          : BorderSide(color: borderColor!),
    );
    Widget content;
    if (loading) {
      content = SizedBox(
        width: spinnerSize,
        height: spinnerSize,
        child: CircularProgressIndicator(
          strokeWidth: spinnerStrokeWidth,
          color: foregroundColor,
          value: progress,
        ),
      );
    } else {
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
      content = icon == null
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
            );
    }
    final button = Material(
      color: bg,
      shape: shape,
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
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: expand ? SizedBox(width: double.infinity, child: button) : button,
    );
  }
}
