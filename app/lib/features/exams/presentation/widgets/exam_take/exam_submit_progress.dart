import 'package:flutter/material.dart';

import '../../../../../shared/widgets/components/components.dart';
import 'exam_save_label.dart';
import 'exam_take_style.dart';
import 'exam_timer_pill.dart';

/// Last-question progress (70:2598 §3): pill y82, bar y119, counter y139.
class ExamSubmitProgress extends StatelessWidget {
  const ExamSubmitProgress({
    super.key,
    required this.remaining,
    required this.answered,
    required this.total,
    required this.index,
    required this.save,
  });

  final Duration remaining;
  final int answered;
  final int total;
  final int index;
  final ExamSaveState save;

  @override
  Widget build(BuildContext context) {
    final value = total == 0 ? 0.0 : answered / total;
    return Padding(
      // Bar x32→358; the answered/counter texts end 2 px further (x360).
      padding: const EdgeInsetsDirectional.fromSTEB(32, 18, 30, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExamTimerPill(remaining: remaining),
              const Spacer(),
              Text(
                '$answered/$total\nAnswered',
                style: examInter(
                  12,
                  FontWeight.w700,
                  ExamTokens.primaryBright,
                  height: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 2),
            child: LinearMeter(
              value: value,
              height: 8,
              trackColor: ExamTokens.surfaceUrgent,
              fillColor: ExamTokens.primary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ExamSaveLabel(state: save, size: 11, lineHeight: 14),
              const Spacer(),
              Text(
                'Current Q: ${index + 1} of $total',
                style: examInter(
                  11,
                  FontWeight.w600,
                  ExamTokens.success,
                  height: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
