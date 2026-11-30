import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../applications/presentation/providers/applications_providers.dart';
import '../../di/exams_di.dart';
import '../../domain/entities/exam.dart';
import '../../domain/entities/exam_result.dart';
import '../../domain/entities/student_exam_entry.dart';

final examProvider = FutureProvider.autoDispose.family<Exam, String>(
  (ref, id) => ref.watch(getExamProvider)(id),
);

final examResultProvider = FutureProvider.autoDispose
    .family<ExamResult, String>(
      (ref, id) => ref.watch(getExamResultProvider)(id),
    );

/// The API has no "my exams" list; exams are discovered through the
/// student's applications (application.examId / opportunity.examId).
final myExamsProvider = FutureProvider.autoDispose<List<StudentExamEntry>>((
  ref,
) async {
  final apps = await ref.watch(myApplicationsProvider.future);
  return ref.watch(getMyExamsProvider)(apps);
});
