import '../repositories/auth_repository.dart';

/// Drops tokens and cached data without contacting the server.
class ClearSession {
  const ClearSession(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.clearSession();
}
