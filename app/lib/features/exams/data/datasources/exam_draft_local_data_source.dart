import '../../../../core/storage/json_cache.dart';
import '../../domain/entities/exam_draft.dart';

/// Device copy of an in-progress exam (`exam.<userId>.<examId>.*` keys).
class ExamDraftLocalDataSource {
  ExamDraftLocalDataSource(this._cache);

  final JsonCache _cache;

  String _key(String draftId) => 'exam.$draftId';

  ExamDraft read(String draftId) {
    final key = _key(draftId);
    final answers = _cache.read('$key.answers');
    return ExamDraft(
      answers: answers is Map ? Map<String, dynamic>.from(answers) : null,
      flags: _cache.readStrings('$key.flags'),
      index: int.tryParse(_cache.readString('$key.index') ?? ''),
      startedAt: DateTime.tryParse(_cache.readString('$key.startedAt') ?? ''),
    );
  }

  Future<void> writeAnswers(String draftId, Map<String, dynamic>? answers) =>
      _cache.write('${_key(draftId)}.answers', answers);

  Future<void> writeIndex(String draftId, String index) =>
      _cache.writeString('${_key(draftId)}.index', index);

  Future<void> writeFlags(String draftId, List<String> flags) =>
      _cache.writeStrings('${_key(draftId)}.flags', flags);

  Future<void> writeStartedAt(String draftId, String startedAt) =>
      _cache.writeString('${_key(draftId)}.startedAt', startedAt);
}
