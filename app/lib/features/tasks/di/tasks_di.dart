import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../data/datasources/tasks_remote_data_source.dart';
import '../data/repositories/tasks_repository_impl.dart';
import '../domain/repositories/tasks_repository.dart';
import '../domain/usecases/create_task.dart';
import '../domain/usecases/get_submissions.dart';
import '../domain/usecases/get_tasks.dart';
import '../domain/usecases/grade_submission.dart';
import '../domain/usecases/submit_task.dart';

final tasksRemoteDataSourceProvider = Provider(
  (ref) => TasksRemoteDataSource(
    ref.watch(apiClientProvider),
    ref.watch(jsonCacheProvider),
  ),
);

final tasksRepositoryProvider = Provider<TasksRepository>(
  (ref) => TasksRepositoryImpl(ref.watch(tasksRemoteDataSourceProvider)),
);

final getTasksProvider = Provider(
  (ref) => GetTasks(ref.watch(tasksRepositoryProvider)),
);
final createTaskProvider = Provider(
  (ref) => CreateTask(ref.watch(tasksRepositoryProvider)),
);
final getSubmissionsProvider = Provider(
  (ref) => GetSubmissions(ref.watch(tasksRepositoryProvider)),
);
final gradeSubmissionProvider = Provider(
  (ref) => GradeSubmission(ref.watch(tasksRepositoryProvider)),
);
final submitTaskProvider = Provider(
  (ref) => SubmitTask(ref.watch(tasksRepositoryProvider)),
);
