import 'package:flutter/material.dart';

/// A single text line laid out in a whole-pixel box: the Figma box height
/// (font size x 1.21, rounded, so 19 / 17 / 24 for 16 / 14 / 20 px). The text
/// keeps its 1.21 line height and may overhang the box by < 0.5 px unclipped,
/// so everything below stays on the pixel grid.
class MentorLineBox extends StatelessWidget {
  const MentorLineBox({super.key, required this.fontSize, required this.child});

  final double fontSize;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final height = (MediaQuery.textScalerOf(context).scale(fontSize) * 1.21)
        .roundToDouble();
    return SizedBox(
      height: height,
      child: OverflowBox(
        minHeight: 0,
        maxHeight: double.infinity,
        alignment: AlignmentDirectional.topStart,
        child: child,
      ),
    );
  }
}
