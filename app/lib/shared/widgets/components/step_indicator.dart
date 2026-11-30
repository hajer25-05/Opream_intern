import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Numbered stepper: circles joined by 1px lines with a label under each
/// (application details). Steps `0..reached` are active.
///
/// Defaults: 25 px circles, 12/600 labels, `start 38 / end 45` inset.
class StepIndicator extends StatelessWidget {
  const StepIndicator({
    super.key,
    required this.labels,
    required this.reached,
    this.circleSize = 25,
    this.activeColor = AppColors.primary,
    this.inactiveColor = const Color(0x755B5454),
    this.activeNumberColor = Colors.white,
    this.inactiveNumberColor = AppColors.textPrimary,
    this.inactiveLabelColor = const Color(0x825B5454),
    this.fontSize = 12,
    this.labelHeight = 15,
    this.labelGap = 9,
    this.lineThickness = 1,
    this.padding = const EdgeInsetsDirectional.only(start: 38, end: 45),
  });

  final List<String> labels;

  /// Index of the last reached step (-1 = none).
  final int reached;
  final double circleSize;
  final Color activeColor;
  final Color inactiveColor;
  final Color activeNumberColor;
  final Color inactiveNumberColor;
  final Color inactiveLabelColor;
  final double fontSize;
  final double labelHeight;
  final double labelGap;
  final double lineThickness;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final n = labels.length;
    bool on(int i) => i <= reached;
    return Padding(
      padding: padding,
      child: LayoutBuilder(
        builder: (context, c) {
          final step = n < 2 ? 0.0 : (c.maxWidth - circleSize) / (n - 1);
          return Column(
            children: [
              Row(
                children: [
                  for (var i = 0; i < n; i++) ...[
                    if (i > 0)
                      Expanded(
                        child: Container(
                          height: lineThickness,
                          color: on(i) && on(i - 1)
                              ? activeColor
                              : inactiveColor,
                        ),
                      ),
                    Container(
                      width: circleSize,
                      height: circleSize,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: on(i) ? activeColor : inactiveColor,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          fontSize: fontSize,
                          fontWeight: FontWeight.w600,
                          color: on(i)
                              ? activeNumberColor
                              : inactiveNumberColor,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: labelGap),
              SizedBox(
                height: labelHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (var i = 0; i < n; i++)
                      PositionedDirectional(
                        start: i * step,
                        top: 0,
                        child: SizedBox(
                          width: math.max(
                            0,
                            i < n - 1 ? step - 4 : c.maxWidth - i * step + 45,
                          ),
                          height: labelHeight,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              labels[i],
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                fontSize: fontSize,
                                fontWeight: FontWeight.w600,
                                color: on(i) ? activeColor : inactiveLabelColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
