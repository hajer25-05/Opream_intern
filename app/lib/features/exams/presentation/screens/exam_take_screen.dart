import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../domain/entities/exam.dart';
import '../providers/exams_providers.dart';
import '../widgets/exam_take/exam_message_view.dart';
import '../widgets/exam_take/exam_session.dart';
import '../widgets/exam_take/exam_take_header.dart';

// The exam result screen reuses the exam flow's header, CTA and tokens.
export '../widgets/exam_take/exam_primary_button.dart' show ExamPrimaryButton;
export '../widgets/exam_take/exam_take_header.dart' show ExamTakeHeader;
export '../widgets/exam_take/exam_take_style.dart' show ExamTokens;

/// Full-screen exam runner (no bottom nav). Figma 70:1830 (+ variants
/// 72:5712, 71:3218, 72:5266, 70:2275) and 70:2598 (last question / submit).
class ExamTakeScreen extends ConsumerWidget {
  const ExamTakeScreen({super.key, required this.examId, this.now});

  final String examId;

  /// Clock used by the countdown; defaults to [DateTime.now] (tests pin it).
  final DateTime Function()? now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exam = ref.watch(examProvider(examId));
    if (exam.hasValue) {
      final e = exam.requireValue;
      if (e.submitted) {
        return ExamMessageView(
          icon: Icons.task_alt,
          title: 'Exam already submitted',
          message:
              'Your answers for this exam have been submitted. You can view your result.',
          actionLabel: 'View Result',
          onAction: () => context.pushReplacement(Routes.examResult(examId)),
          onBack: () => exitExam(context, examId),
        );
      }
      if (e.questions.isEmpty) {
        return ExamMessageView(
          icon: Icons.quiz_outlined,
          title: 'No questions yet',
          message: 'This exam has no questions yet. Please check back later.',
          actionLabel: 'Go Back',
          onAction: () => exitExam(context, examId),
          onBack: () => exitExam(context, examId),
        );
      }
      return ExamSession(
        key: ValueKey(e.id),
        examId: examId,
        exam: e,
        now: now ?? DateTime.now,
      );
    }
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            ExamTakeHeader(onBack: () => exitExam(context, examId)),
            Expanded(
              child: AsyncView<Exam>(
                value: exam,
                onRetry: () => ref.invalidate(examProvider(examId)),
                data: (_) => const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
