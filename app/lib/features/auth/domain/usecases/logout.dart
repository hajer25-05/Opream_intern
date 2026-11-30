import '../repositories/auth_repository.dart';

/// Revokes the refresh token (best effort) and drops the local session.
class Logout {
  const Logout(this._repository);

  final AuthRepository _repository;

  Future<void> call() async {
    await _repository.logout();
    await _repository.clearSession();
  }
}
