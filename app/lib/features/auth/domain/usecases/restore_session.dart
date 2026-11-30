import '../../../../core/error/app_exception.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

/// Restores the stored session at start-up. Returns the signed-in user, or
/// null when there is no (valid) session. Offline / server down keeps the
/// session with the last known user so screens can show cached data.
class RestoreSession {
  const RestoreSession(this._repository);

  final AuthRepository _repository;

  Future<AppUser?> call() async {
    if (!await _repository.hasSession()) return null;
    try {
      return await _repository.currentUser();
    } on AppException catch (e) {
      if (e.isUnauthorized) {
        await _repository.clearSession();
        return null;
      }
      return _repository.lastKnownUser();
    }
  }
}
