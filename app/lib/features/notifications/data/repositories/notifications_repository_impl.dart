import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_remote_data_source.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  NotificationsRepositoryImpl(this._remote);

  final NotificationsRemoteDataSource _remote;

  @override
  Future<List<AppNotification>> getNotifications({bool? unread}) =>
      _remote.notifications(unread: unread);

  @override
  Future<int?> getUnreadTotal() => _remote.unreadTotal();

  @override
  Future<void> markRead(List<String> ids) => _remote.markRead(ids);

  @override
  Future<void> registerDevice(String token, String platform) =>
      _remote.registerDevice(token, platform);
}
