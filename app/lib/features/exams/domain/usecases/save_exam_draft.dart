import '../repositories/exam_draft_repository.dart';

/// Mirrors parts of an in-progress exam on the device.
class SaveExamDraft {
  const SaveExamDraft(this._repository);

  final ExamDraftRepository _repository;

  Future<void> call(
    String draftId, {
    Map<String, dynamic>? answers,
    int? index,
    List<String>? flags,
    DateTime? startedAt,
  }) => _repository.saveDraft(
    draftId,
    answers: answers,
    index: index,
    flags: flags,
    startedAt: startedAt,
  );
}
