import '../repositories/sessions_repository.dart';

/// Reschedules a session ([start] + [end]) and/or edits its notes
/// ([description]).
class UpdateSession {
  const UpdateSession(this._repository);

  final SessionsRepository _repository;

  Future<void> call(
    String id, {
    DateTime? start,
    DateTime? end,
    String? description,
  }) => _repository.updateSession(
    id,
    start: start,
    end: end,
    description: description,
  );
}
