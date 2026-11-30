import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/exam_result.dart';
import '../../../../core/router/routes.dart';
import '../../../../shared/widgets/async_view.dart';
import '../providers/exams_providers.dart';
import '../widgets/exam_result_body.dart';
import 'exam_take_screen.dart' show ExamPrimaryButton, ExamTakeHeader;

/// Exam result (not in Figma) — built in the exam visual language
/// (white background, #1D4DA1 / #0050CB primaries, exam header).
class ExamResultScreen extends ConsumerWidget {
  const ExamResultScreen({super.key, required this.examId});

  final String examId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(examResultProvider(examId));
    final exam = ref.watch(examProvider(examId)).value;
    void back() => context.go(Routes.studentApplications);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) back();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              ExamTakeHeader(title: 'Exam Result', onBack: back),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(examResultProvider(examId));
                    try {
                      await ref.read(examResultProvider(examId).future);
                    } catch (_) {}
                  },
                  child: AsyncView<ExamResult>(
                    value: result,
                    onRetry: () => ref.invalidate(examResultProvider(examId)),
                    data: (r) => ExamResultBody(result: r, exam: exam),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: ExamPrimaryButton(
                  label: 'Back to Applications',
                  icon: const Icon(
                    Icons.work_outline,
                    size: 18,
                    color: Colors.white,
                  ),
                  onPressed: back,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
