import 'package:flutter/material.dart';

import '../../../../../shared/widgets/components/components.dart';
import 'exam_save_label.dart';
import 'exam_take_style.dart';
import 'exam_timer_pill.dart';

/// Canonical progress block (70:1830: pill y90, bar y130, counter y148–168).
class ExamProgress extends StatelessWidget {
  const ExamProgress({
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
      padding: const EdgeInsetsDirectional.fromSTEB(28, 26, 36, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // The pill ends 4 px above the "% Complete" baseline row.
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 4, bottom: 4),
                child: ExamTimerPill(remaining: remaining),
              ),
              const Spacer(),
              Text(
                '${(value * 100).round()}% Complete',
                style: examInter(
                  12,
                  FontWeight.w500,
                  ExamTokens.textSecondary,
                  height: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearMeter(
            value: value,
            height: 6,
            trackColor: ExamTokens.surfaceHigh,
            fillColor: ExamTokens.primary,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Question ${index + 1} of $total',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: examInter(
                    14,
                    FontWeight.w600,
                    ExamTokens.text,
                    height: 20,
                  ),
                ),
              ),
              ExamSaveLabel(state: save),
            ],
          ),
        ],
      ),
    );
  }
}
