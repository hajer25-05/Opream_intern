import '../repositories/exam_draft_repository.dart';

class ClearExamDraft {
  const ClearExamDraft(this._repository);

  final ExamDraftRepository _repository;

  Future<void> call(String draftId) => _repository.clearDraft(draftId);
}
