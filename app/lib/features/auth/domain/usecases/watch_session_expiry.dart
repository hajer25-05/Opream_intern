import '../repositories/auth_repository.dart';

/// Registers a handler that runs when the session can no longer be refreshed.
class WatchSessionExpiry {
  const WatchSessionExpiry(this._repository);

  final AuthRepository _repository;

  void call(void Function() onExpired) =>
      _repository.onSessionExpired(onExpired);
}
