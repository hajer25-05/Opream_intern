import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Horizontal progress bar: a rounded track with a proportional fill.
/// [value] is clamped to 0..1.
class LinearMeter extends StatelessWidget {
  const LinearMeter({
    super.key,
    required this.value,
    this.height = 8,
    this.trackColor = AppColors.primaryA15,
    this.fillColor = AppColors.primary,
    this.radius = 9999,
  });

  final double value;
  final double height;
  final Color trackColor;
  final Color fillColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return Semantics(
      value: '${(value.clamp(0.0, 1.0) * 100).round()}%',
      child: Container(
        height: height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: trackColor, borderRadius: r),
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: value.clamp(0.0, 1.0),
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(color: fillColor, borderRadius: r),
          ),
        ),
      ),
    );
  }
}
