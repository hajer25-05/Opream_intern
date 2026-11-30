import '../repositories/notifications_repository.dart';

class MarkNotificationsRead {
  const MarkNotificationsRead(this._repository);

  final NotificationsRepository _repository;

  Future<void> call(List<String> ids) => _repository.markRead(ids);
}
