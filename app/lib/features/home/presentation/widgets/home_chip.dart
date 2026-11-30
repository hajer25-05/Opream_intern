import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Shared pill (Figma "Frame 60"): 60x15 min, radius 20, 30% brand fill.
/// The 1px border is added on top of [horizontalPadding].
class HomeChip extends StatelessWidget {
  const HomeChip({
    super.key,
    required this.label,
    required this.style,
    this.horizontalPadding = 7,
  });

  final String label;
  final TextStyle style;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 15,
      constraints: const BoxConstraints(minWidth: 60),
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      decoration: BoxDecoration(
        color: AppColors.primaryA30,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primaryA50),
      ),
      child: Center(
        widthFactor: 1,
        child: Text(label, maxLines: 1, style: style),
      ),
    );
  }
}

// Label mapping
