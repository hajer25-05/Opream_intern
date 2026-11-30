import '../../domain/entities/exam_draft.dart';
import '../../domain/repositories/exam_draft_repository.dart';
import '../datasources/exam_draft_local_data_source.dart';

class ExamDraftRepositoryImpl implements ExamDraftRepository {
  ExamDraftRepositoryImpl(this._local);

  final ExamDraftLocalDataSource _local;

  @override
  ExamDraft getDraft(String draftId) => _local.read(draftId);

  @override
  Future<void> saveDraft(
    String draftId, {
    Map<String, dynamic>? answers,
    int? index,
    List<String>? flags,
    DateTime? startedAt,
  }) => Future.wait([
    if (answers != null) _local.writeAnswers(draftId, answers),
    if (index != null) _local.writeIndex(draftId, '$index'),
    if (flags != null) _local.writeFlags(draftId, flags),
    if (startedAt != null)
      _local.writeStartedAt(draftId, startedAt.toIso8601String()),
  ]);

  @override
  Future<void> clearDraft(String draftId) => Future.wait([
    _local.writeIndex(draftId, ''),
    _local.writeStartedAt(draftId, ''),
    _local.writeFlags(draftId, const []),
    _local.writeAnswers(draftId, null),
  ]);
}
