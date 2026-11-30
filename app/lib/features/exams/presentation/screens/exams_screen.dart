import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../../applications/presentation/providers/applications_providers.dart';
import '../providers/exams_providers.dart';
import '../../domain/entities/student_exam_entry.dart';
import '../providers/exam_intro_status.dart';
import '../widgets/exam_card.dart';

/// Exams tab (not in Figma): the student's assessments, drawn in the visual
/// language of the Applications list (design/specs/applications.md).
class ExamsScreen extends ConsumerWidget {
  const ExamsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exams = ref.watch(myExamsProvider);

    Future<void> refresh() async {
      ref.invalidate(myApplicationsProvider);
      ref.invalidate(myExamsProvider);
      try {
        await ref.read(myExamsProvider.future);
      } catch (_) {
        // Error state is rendered by AsyncView.
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 13),
            const Padding(
              padding: EdgeInsetsDirectional.only(start: 41),
              child: Text(
                'Exams',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: RefreshIndicator(
                onRefresh: refresh,
                child: AsyncView<List<StudentExamEntry>>(
                  value: exams,
                  onRetry: () => ref.invalidate(myExamsProvider),
                  data: (list) {
                    if (list.isEmpty) {
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 40),
                          EmptyState(
                            icon: Icons.assignment_outlined,
                            message:
                                'No assessments yet — they appear here when an application reaches the assessment stage.',
                          ),
                        ],
                      );
                    }
                    final sorted = [...list]..sort(_byPriority);
                    return ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: sorted.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 17),
                      itemBuilder: (context, i) => ExamCard(
                        entry: sorted[i],
                        onTap: () =>
                            context.push(Routes.exam(sorted[i].examId)),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Available first, then upcoming, then submitted / closed.
int _byPriority(StudentExamEntry a, StudentExamEntry b) {
  int rank(StudentExamEntry e) =>
      switch (examAvailability(e.exam, application: e.application)) {
        ExamAvailability.available => 0,
        ExamAvailability.upcoming => 1,
        ExamAvailability.submitted => 2,
        ExamAvailability.closed => 3,
        ExamAvailability.unavailable => 4,
      };
  return rank(a).compareTo(rank(b));
}
