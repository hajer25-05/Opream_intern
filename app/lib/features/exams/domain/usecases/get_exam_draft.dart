import '../entities/exam_draft.dart';
import '../repositories/exam_draft_repository.dart';

class GetExamDraft {
  const GetExamDraft(this._repository);

  final ExamDraftRepository _repository;

  ExamDraft call(String draftId) => _repository.getDraft(draftId);
}
