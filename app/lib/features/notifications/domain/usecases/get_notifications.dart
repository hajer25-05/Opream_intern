import '../entities/app_notification.dart';
import '../repositories/notifications_repository.dart';

/// Notifications, newest first.
class GetNotifications {
  const GetNotifications(this._repository);

  final NotificationsRepository _repository;

  Future<List<AppNotification>> call({bool? unread}) async {
    final list = await _repository.getNotifications(unread: unread);
    list.sort(
      (a, b) =>
          (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
    );
    return list;
  }
}
