import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../placements/presentation/providers/placements_providers.dart';
import '../../di/tasks_di.dart';
import '../../domain/entities/mentor_task_entry.dart';
import '../../domain/entities/task_item.dart';
import '../../domain/entities/task_submission.dart';

final placementTasksProvider = FutureProvider.autoDispose
    .family<List<TaskItem>, String>(
      (ref, id) => ref.watch(getTasksProvider)(id),
    );

final taskSubmissionsProvider = FutureProvider.autoDispose
    .family<List<TaskSubmission>, String>(
      (ref, taskId) => ref.watch(getSubmissionsProvider)(taskId),
    );

/// Aggregates tasks + submissions across all of the mentor's placements.
final mentorTaskEntriesProvider =
    FutureProvider.autoDispose<List<MentorTaskEntry>>((ref) async {
      final getTasks = ref.watch(getTasksProvider);
      final getSubmissions = ref.watch(getSubmissionsProvider);
      final placements = await ref.watch(mentorPlacementsProvider.future);
      final perPlacement = await Future.wait(
        placements.map((p) async {
          try {
            final tasks = await getTasks(p.id);
            return await Future.wait(
              tasks.map((t) async {
                List<TaskSubmission> subs = const [];
                try {
                  subs = await getSubmissions(t.id, taskTitle: t.title);
                } catch (_) {}
                return MentorTaskEntry(
                  task: t,
                  placement: p,
                  submissions: subs,
                );
              }),
            );
          } catch (_) {
            return <MentorTaskEntry>[];
          }
        }),
      );
      return perPlacement.expand((e) => e).toList();
    });
