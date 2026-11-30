import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';
import 'student_details_tokens.dart';

class StudentPerformanceCard extends StatelessWidget {
  const StudentPerformanceCard({super.key, required this.score});

  final num? score;

  @override
  Widget build(BuildContext context) {
    final s = score?.clamp(0, 100);
    final (String label, Color color) = switch (s) {
      null => ('Not evaluated yet', sdOutline),
      >= 85 => ('Exceeds expectations', sdSuccess),
      >= 70 => ('Meets expectations', sdSuccess),
      _ => ('Below expectations', sdError),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: sdCardDecoration,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Performance',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: sdText(
                      14,
                      FontWeight.w600,
                      sdOnSurface,
                      height: 20 / 14,
                    ),
                  ),
                ),
                const FigmaIcon('$sdAssets/performance.svg'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        s == null ? '–' : sdNum(s),
                        style: sdText(
                          26,
                          FontWeight.w700,
                          sdOnSurface,
                          height: 34 / 26,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '/100',
                        style: sdText(
                          14,
                          FontWeight.w400,
                          sdSecondary,
                          height: 20 / 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // Track and fill are both pills (radius 9999), so the fill
                // has a round end (exact.md §5).
                LinearProgressIndicator(
                  value: (s ?? 0) / 100,
                  minHeight: 8,
                  borderRadius: const BorderRadius.all(Radius.circular(9999)),
                  backgroundColor: sdTrack,
                  color: sdSuccessFill,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                if (s != null && s >= 70) ...[
                  const FigmaIcon('$sdAssets/trending_up.svg'),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: sdText(
                        11,
                        FontWeight.w500,
                        color,
                        height: 14 / 11,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
