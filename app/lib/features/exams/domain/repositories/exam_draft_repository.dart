import '../entities/exam_draft.dart';

/// Device-only store for in-progress exams.
abstract interface class ExamDraftRepository {
  ExamDraft getDraft(String draftId);

  /// Writes the given parts of the draft; parts left null are not touched.
  Future<void> saveDraft(
    String draftId, {
    Map<String, dynamic>? answers,
    int? index,
    List<String>? flags,
    DateTime? startedAt,
  });

  Future<void> clearDraft(String draftId);
}
