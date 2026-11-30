import 'package:flutter/material.dart';

import '../../../../../core/utils/format.dart';
import '../../../../../shared/widgets/figma_icon.dart';
import 'exam_take_style.dart';

class ExamTimerPill extends StatelessWidget {
  const ExamTimerPill({super.key, required this.remaining});

  final Duration remaining;

  @override
  Widget build(BuildContext context) {
    final text = Fmt.countdown(remaining);
    final urgent = remaining <= const Duration(minutes: 10);
    return Semantics(
      label: 'Time remaining $text',
      child: urgent
          // 70:2611: 100×25, padding 4/12/4/12 (+2 empty 6 px gap slots), gap 6.
          ? Container(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 24, 4),
              decoration: BoxDecoration(
                color: ExamTokens.surfaceUrgent,
                borderRadius: BorderRadius.circular(9999),
                boxShadow: examShadowSm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Live dot "pulses" with the 1 s tick (no endless animation).
                  Opacity(
                    opacity: remaining.inSeconds.isOdd ? 1 : 0.4,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: ExamTokens.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const FigmaIcon(
                    '$examSubmitAsset/timer.svg',
                    width: 11.25,
                    height: 13.125,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    text,
                    style: examInter(
                      12,
                      FontWeight.w600,
                      ExamTokens.text,
                      height: 16,
                    ),
                  ),
                ],
              ),
            )
          // 70:2198: h28, padding 4/12, gap 6.
          : Container(
              height: 28,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: ExamTokens.primaryContainer,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const FigmaIcon(
                    '$examQuestionAsset/timer.svg',
                    width: 12,
                    height: 14,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    text,
                    style: examInter(
                      14,
                      FontWeight.w600,
                      ExamTokens.onPrimaryContainer,
                      height: 20,
                      ls: -0.3,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
