import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../applications/domain/entities/application.dart';
import '../../domain/entities/exam.dart';
import '../../domain/entities/exam_result.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../../core/router/routes.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../../applications/presentation/providers/applications_providers.dart';
import '../providers/exams_providers.dart';
import '../providers/exam_intro_status.dart';
import '../widgets/exam_action_bar.dart';
import '../widgets/exam_briefing.dart';
import '../widgets/exam_candidate_section.dart';
import '../widgets/exam_intro_header.dart';
import '../widgets/exam_metrics_banner.dart';
import '../widgets/exam_syllabus.dart';

class ExamIntroScreen extends ConsumerStatefulWidget {
  const ExamIntroScreen({super.key, required this.examId});
  final String examId;

  @override
  ConsumerState<ExamIntroScreen> createState() => _ExamIntroScreenState();
}

class _ExamIntroScreenState extends ConsumerState<ExamIntroScreen> {
  bool _agreed = false;

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.studentExams);
    }
  }

  @override
  Widget build(BuildContext context) {
    final examAsync = ref.watch(examProvider(widget.examId));
    final user = ref.watch(currentUserProvider);
    // `GET /api/exams/{id}/result`: a result means the exam was already
    // submitted. 404 / errors / loading simply mean "not submitted" and never
    // block the screen.
    final result = switch (ref.watch(examResultProvider(widget.examId))) {
      AsyncData(:final value) => value,
      _ => null,
    };
    // The application this exam belongs to (company / role fallback and
    // submission info). Optional: the screen works without it.
    final apps = ref.watch(myApplicationsProvider).value ?? const <Application>[];
    Application? app;
    for (final a in apps) {
      if (a.examId == widget.examId) {
        app = a;
        break;
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          ExamIntroHeader(user: user, onBack: _back),
          Expanded(
            child: AsyncView<Exam>(
              value: examAsync,
              onRetry: () => ref.invalidate(examProvider(widget.examId)),
              data: (exam) => _Body(
                exam: exam,
                user: user,
                application: app,
                result: result,
                agreed: _agreed,
                onAgreedChanged: (v) => setState(() => _agreed = v),
                onRefresh: () async {
                  ref.invalidate(myApplicationsProvider);
                  ref.invalidate(examResultProvider(widget.examId));
                  ref.invalidate(examProvider(widget.examId));
                  await ref.read(examProvider(widget.examId).future);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Body

class _Body extends StatelessWidget {
  const _Body({
    required this.exam,
    required this.user,
    required this.application,
    required this.result,
    required this.agreed,
    required this.onAgreedChanged,
    required this.onRefresh,
  });

  final Exam exam;
  final AppUser? user;
  final Application? application;
  final ExamResult? result;
  final bool agreed;
  final ValueChanged<bool> onAgreedChanged;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final availability = examAvailability(exam, application: application, result: result);
    final submitted = availability == ExamAvailability.submitted;
    final company = exam.companyName.isNotEmpty ? exam.companyName : (application?.companyName ?? '');
    final role = exam.opportunityTitle.isNotEmpty
        ? exam.opportunityTitle
        : (application?.trackTitle?.isNotEmpty ?? false)
            ? application!.trackTitle!
            : (application?.title ?? '');
    final title = exam.title.trim().isNotEmpty
        ? exam.title.trim()
        : role.isNotEmpty
            ? '$role Assessment'
            : 'Assessment';

    // The agreement row and CTA scroll with the content, as in the design.
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + MediaQuery.paddingOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExamBriefing(
              stage: (exam.stageLabel?.isNotEmpty ?? false) ? exam.stageLabel! : 'Stage 02 • Assessment',
              title: title,
              company: company,
              role: role,
            ),
            const SizedBox(height: 22),
            ExamMetricsBanner(exam: exam),
            const SizedBox(height: 16),
            ExamCandidateSection(user: user, availability: availability, exam: exam),
            const SizedBox(height: 16),
            ExamSyllabus(exam: exam),
            const SizedBox(height: 16),
            ExamActionBar(
              exam: exam,
              user: user,
              availability: availability,
              agreed: agreed,
              onAgreedChanged: onAgreedChanged,
              onStart: () => context.push(submitted ? Routes.examResult(exam.id) : Routes.examTake(exam.id)),
            ),
          ],
        ),
      ),
    );
  }
}
