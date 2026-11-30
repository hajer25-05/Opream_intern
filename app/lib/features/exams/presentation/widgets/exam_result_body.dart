import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_controller.dart';
import '../../domain/entities/exam.dart';
import '../../domain/entities/exam_result.dart';
import '../screens/exam_take_screen.dart' show ExamTokens;

TextStyle _inter(
  double size,
  FontWeight weight,
  Color color, {
  double? height,
  double? ls,
}) => TextStyle(
  fontFamily: 'Inter',
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height == null ? null : height / size,
  letterSpacing: ls,
);

enum _Outcome { passed, failed, pending, submitted }

class ExamResultBody extends ConsumerWidget {
  const ExamResultBody({super.key, required this.result, required this.exam});

  final ExamResult result;
  final Exam? exam;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final r = result;
    final status = r.status.toLowerCase();
    num? pct = r.percentage;
    if (pct == null && r.score != null && (r.maxScore ?? 0) > 0) {
      pct = r.score! / r.maxScore! * 100;
    }
    final pending =
        r.pendingManual ||
        status.contains('pending') ||
        status.contains('review');
    final passed =
        r.passed ??
        (exam?.passMark != null && pct != null && !pending
            ? pct >= exam!.passMark!
            : null);
    final outcome = pending
        ? _Outcome.pending
        : passed == true
        ? _Outcome.passed
        : passed == false
        ? _Outcome.failed
        : _Outcome.submitted;
    final name = user?.greetingName ?? '';

    final (chipLabel, chipBg, chipFg, chipIcon) = switch (outcome) {
      _Outcome.passed => (
        'Passed',
        ExamTokens.successContainer,
        const Color(0xFF002113),
        Icons.check_circle,
      ),
      _Outcome.failed => (
        'Not passed',
        ExamTokens.errorContainer,
        const Color(0xFF93000A),
        Icons.cancel,
      ),
      _Outcome.pending => (
        'Pending grading',
        ExamTokens.tint,
        const Color(0xFF131B2E),
        Icons.hourglass_top,
      ),
      _Outcome.submitted => (
        'Submitted',
        ExamTokens.tint,
        const Color(0xFF131B2E),
        Icons.task_alt,
      ),
    };
    final headline = switch (outcome) {
      _Outcome.passed =>
        name.isEmpty ? 'Congratulations!' : 'Congratulations, $name!',
      _Outcome.failed => 'Thanks for taking the exam',
      _Outcome.pending => 'Exam submitted',
      _Outcome.submitted => 'Exam submitted',
    };
    final message = switch (outcome) {
      _Outcome.passed =>
        'You passed the assessment. Your result has been shared with the hiring team — '
            'track the next steps from your applications.',
      _Outcome.failed =>
        'Your score did not reach the pass mark this time. Your result has been recorded '
            'on your application.',
      _Outcome.pending =>
        'Some answers need manual grading. You\'ll be notified as soon as your final '
            'score is ready.',
      _Outcome.submitted =>
        'Your answers were submitted successfully. Your result will appear here once it '
            'is available.',
    };

    final nextSteps = switch (outcome) {
      _Outcome.passed =>
        'Your application status updates automatically. You\'ll get a notification when '
            'the company moves you to the next stage.',
      _Outcome.failed =>
        'Your result has been recorded on your application. You\'ll be notified of any '
            'update.',
      _Outcome.pending =>
        'Grading is in progress. Your score and application status will update '
            'automatically once the company finishes reviewing your answers.',
      _Outcome.submitted =>
        'Your application status updates automatically. You\'ll get a notification '
            'as soon as your result is available.',
    };

    String fmt(num? v) => v == null
        ? '–'
        : (v == v.roundToDouble()
              ? v.toInt().toString()
              : v.toStringAsFixed(1));
    final scoreText = r.score == null
        ? '–'
        : (r.maxScore == null
              ? fmt(r.score)
              : '${fmt(r.score)}/${fmt(r.maxScore)}');
    final showScore = pct != null && outcome != _Outcome.pending;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
      children: [
        if ((exam?.title ?? '').isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              children: [
                Text(
                  exam!.title,
                  textAlign: TextAlign.center,
                  style: _inter(
                    13,
                    FontWeight.w600,
                    ExamTokens.primaryBright,
                    height: 18,
                    ls: 0.3,
                  ),
                ),
                if (exam!.companyName.isNotEmpty ||
                    exam!.opportunityTitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    [
                      exam!.companyName,
                      exam!.opportunityTitle,
                    ].where((s) => s.isNotEmpty).join(' • '),
                    textAlign: TextAlign.center,
                    style: _inter(
                      13,
                      FontWeight.w400,
                      const Color(0xFF565E74),
                      height: 18,
                    ),
                  ),
                ],
              ],
            ),
          ),
        Center(
          child: SizedBox(
            width: 148,
            height: 148,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: showScore ? (pct / 100).clamp(0.0, 1.0).toDouble() : 0,
                  strokeWidth: 10,
                  strokeCap: StrokeCap.round,
                  color: outcome == _Outcome.failed
                      ? ExamTokens.error
                      : ExamTokens.primary,
                  backgroundColor: ExamTokens.surfaceHigh,
                ),
                Center(
                  child: showScore
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${pct.round()}%',
                              style: _inter(
                                34,
                                FontWeight.w700,
                                ExamTokens.text,
                                height: 40,
                              ),
                            ),
                            Text(
                              'Score',
                              style: _inter(
                                12,
                                FontWeight.w500,
                                ExamTokens.textSecondary,
                                height: 16,
                              ),
                            ),
                          ],
                        )
                      : Icon(
                          chipIcon,
                          size: 44,
                          color: ExamTokens.primaryBright,
                        ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: chipBg,
              borderRadius: BorderRadius.circular(9999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(chipIcon, size: 14, color: chipFg),
                const SizedBox(width: 6),
                Text(
                  chipLabel,
                  style: _inter(12, FontWeight.w600, chipFg, height: 16),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          headline,
          textAlign: TextAlign.center,
          style: _inter(
            22,
            FontWeight.w600,
            ExamTokens.text,
            height: 28,
            ls: -0.55,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: _inter(
            14,
            FontWeight.w400,
            ExamTokens.textSecondary,
            height: 20,
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: ExamTokens.surfaceLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Stat(
                  value: outcome == _Outcome.pending && r.score == null
                      ? '–'
                      : scoreText,
                  label: 'Score',
                ),
                const SizedBox(width: 8),
                _Stat(
                  value: showScore ? '${fmt(pct)}%' : '–',
                  label: 'Percentage',
                ),
                const SizedBox(width: 8),
                _Stat(
                  value: exam?.passMark == null
                      ? '–'
                      : '${fmt(exam!.passMark)}%',
                  label: 'Pass Mark',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                offset: Offset(0, 1),
                blurRadius: 2,
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: ExamTokens.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.info_outline,
                  size: 18,
                  color: ExamTokens.primaryBright,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'What happens next?',
                      style: _inter(
                        14,
                        FontWeight.w600,
                        ExamTokens.text,
                        height: 20,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      nextSteps,
                      style: _inter(
                        13,
                        FontWeight.w400,
                        ExamTokens.textSecondary,
                        height: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _inter(18, FontWeight.w700, ExamTokens.text, height: 22.5),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: _inter(
              11,
              FontWeight.w500,
              ExamTokens.textSecondary,
              height: 14,
            ),
          ),
        ],
      ),
    ),
  );
}
