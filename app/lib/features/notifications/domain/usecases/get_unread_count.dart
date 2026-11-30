import '../repositories/notifications_repository.dart';

/// Unread total reported by the backend (covers more than the first page);
/// null when the backend does not send it.
class GetUnreadCount {
  const GetUnreadCount(this._repository);

  final NotificationsRepository _repository;

  Future<int?> call() => _repository.getUnreadTotal();
}
