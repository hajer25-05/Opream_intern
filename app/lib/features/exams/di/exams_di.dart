import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../data/datasources/exam_draft_local_data_source.dart';
import '../data/datasources/exams_remote_data_source.dart';
import '../data/repositories/exam_draft_repository_impl.dart';
import '../data/repositories/exams_repository_impl.dart';
import '../domain/repositories/exam_draft_repository.dart';
import '../domain/repositories/exams_repository.dart';
import '../domain/usecases/autosave_answers.dart';
import '../domain/usecases/clear_exam_draft.dart';
import '../domain/usecases/get_exam.dart';
import '../domain/usecases/get_exam_draft.dart';
import '../domain/usecases/get_exam_result.dart';
import '../domain/usecases/get_my_exams.dart';
import '../domain/usecases/save_exam_draft.dart';
import '../domain/usecases/submit_exam.dart';

final examsRemoteDataSourceProvider = Provider(
  (ref) => ExamsRemoteDataSource(ref.watch(apiClientProvider)),
);

final examsRepositoryProvider = Provider<ExamsRepository>(
  (ref) => ExamsRepositoryImpl(ref.watch(examsRemoteDataSourceProvider)),
);

final examDraftLocalDataSourceProvider = Provider(
  (ref) => ExamDraftLocalDataSource(ref.watch(jsonCacheProvider)),
);

final examDraftRepositoryProvider = Provider<ExamDraftRepository>(
  (ref) => ExamDraftRepositoryImpl(ref.watch(examDraftLocalDataSourceProvider)),
);

final getExamProvider = Provider(
  (ref) => GetExam(ref.watch(examsRepositoryProvider)),
);
final autosaveAnswersProvider = Provider(
  (ref) => AutosaveAnswers(ref.watch(examsRepositoryProvider)),
);
final submitExamProvider = Provider(
  (ref) => SubmitExam(ref.watch(examsRepositoryProvider)),
);
final getExamResultProvider = Provider(
  (ref) => GetExamResult(ref.watch(examsRepositoryProvider)),
);
final getMyExamsProvider = Provider(
  (ref) => GetMyExams(ref.watch(examsRepositoryProvider)),
);

final getExamDraftProvider = Provider(
  (ref) => GetExamDraft(ref.watch(examDraftRepositoryProvider)),
);
final saveExamDraftProvider = Provider(
  (ref) => SaveExamDraft(ref.watch(examDraftRepositoryProvider)),
);
final clearExamDraftProvider = Provider(
  (ref) => ClearExamDraft(ref.watch(examDraftRepositoryProvider)),
);
