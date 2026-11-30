import 'package:flutter/material.dart';

import 'exam_take_style.dart';

/// Autosave state shown next to the question counter.
enum ExamSaveState { idle, saving, saved }

class ExamSaveLabel extends StatelessWidget {
  const ExamSaveLabel({
    super.key,
    required this.state,
    this.size = 12,
    this.lineHeight = 16,
  });

  final ExamSaveState state;
  final double size;
  final double lineHeight;

  @override
  Widget build(BuildContext context) {
    if (state == ExamSaveState.idle) return const SizedBox.shrink();
    final saving = state == ExamSaveState.saving;
    return Text(
      saving ? 'Saving…' : 'Auto-recorded',
      style: examInter(
        size,
        FontWeight.w500,
        saving ? ExamTokens.textSecondary : ExamTokens.primary,
        height: lineHeight,
      ),
    );
  }
}
