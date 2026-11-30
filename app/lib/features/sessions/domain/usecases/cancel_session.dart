import '../repositories/sessions_repository.dart';

class CancelSession {
  const CancelSession(this._repository);

  final SessionsRepository _repository;

  Future<void> call(String id, String reason) =>
      _repository.cancelSession(id, reason);
}
