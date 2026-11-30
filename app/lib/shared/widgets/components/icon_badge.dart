import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Coloured badge behind an icon: a circle (default) or rounded square
/// (set [radius]). Used for step markers, list-tile leading icons, header
/// glyphs. The [child] is centred.
class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.child,
    this.size = 32,
    this.color = AppColors.primaryA15,
    this.radius,
    this.borderColor,
    this.shadows,
  });

  final Widget child;
  final double size;
  final Color color;

  /// Null = circle; otherwise a rounded square with this radius.
  final double? radius;
  final Color? borderColor;
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: radius == null ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: radius == null ? null : BorderRadius.circular(radius!),
        border: borderColor == null ? null : Border.all(color: borderColor!),
        boxShadow: shadows,
      ),
      child: child,
    );
  }
}
