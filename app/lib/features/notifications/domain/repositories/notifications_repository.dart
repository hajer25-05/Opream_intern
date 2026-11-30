import '../entities/app_notification.dart';

abstract interface class NotificationsRepository {
  Future<List<AppNotification>> getNotifications({bool? unread});

  /// Server-side unread total, or null when the backend does not report it.
  Future<int?> getUnreadTotal();

  Future<void> markRead(List<String> ids);

  /// Registers a push token for this device.
  Future<void> registerDevice(String token, String platform);
}
