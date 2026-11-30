import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../tasks/domain/entities/task_item.dart';
import '../../../tasks/domain/entities/task_submission.dart';
import '../../../tasks/presentation/providers/tasks_providers.dart';

/// Latest graded submission across the placement's tasks.
class GradedSubmission {
  GradedSubmission(this.task, this.submission);

  final TaskItem task;
  final TaskSubmission submission;
}

final latestGradedProvider = FutureProvider.autoDispose
    .family<GradedSubmission?, String>((ref, placementId) async {
      final tasks = await ref.watch(placementTasksProvider(placementId).future);
      final perTask = await Future.wait(
        tasks.map((t) async {
          try {
            final subs = await ref.watch(taskSubmissionsProvider(t.id).future);
            return subs
                .where((s) => s.score != null)
                .map((s) => GradedSubmission(t, s))
                .toList();
          } catch (_) {
            return <GradedSubmission>[];
          }
        }),
      );
      final all = perTask.expand((e) => e).toList()
        ..sort(
          (a, b) => (b.submission.submittedAt ?? DateTime(0)).compareTo(
            a.submission.submittedAt ?? DateTime(0),
          ),
        );
      return all.isEmpty ? null : all.first;
    });
