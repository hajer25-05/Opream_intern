import 'package:flutter/material.dart';

/// Bordered rounded card. Defaults are the Figma card: radius 20, 1px
/// `rgba(29,77,161,.31)` border, transparent fill. Tappable when [onTap] is
/// given (ink ripple clipped to the radius).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.radius = 20,
    this.borderColor = const Color(0x4F1D4DA1),
    this.borderWidth = 1,
    this.color = Colors.transparent,
    this.padding,
    this.margin,
    this.height,
    this.width,
    this.shadows,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double radius;

  /// Null = no border.
  final Color? borderColor;
  final double borderWidth;
  final Color color;
  final EdgeInsetsGeometry? padding;

  /// Outer spacing (e.g. the screen's 16 px side gutter).
  final EdgeInsetsGeometry? margin;
  final double? height;
  final double? width;
  final List<BoxShadow>? shadows;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    final side = borderColor == null
        ? BorderSide.none
        : BorderSide(color: borderColor!, width: borderWidth);
    Widget inner = padding == null
        ? child
        : Padding(padding: padding!, child: child);
    if (height != null || width != null) {
      inner = SizedBox(height: height, width: width, child: inner);
    }

    Widget card = Material(
      color: color,
      shape: RoundedRectangleBorder(borderRadius: borderRadius, side: side),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? inner : InkWell(onTap: onTap, child: inner),
    );
    if (shadows != null) {
      card = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: shadows,
        ),
        child: card,
      );
    }
    if (onTap != null || semanticLabel != null) {
      card = Semantics(
        button: onTap != null,
        label: semanticLabel,
        child: card,
      );
    }
    return margin == null ? card : Padding(padding: margin!, child: card);
  }
}
