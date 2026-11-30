import '../../../../core/network/cached_remote_source.dart';
import '../../../../core/network/json.dart';
import '../../domain/entities/app_notification.dart';
import '../models/app_notification_model.dart';

class NotificationsRemoteDataSource extends CachedRemoteSource {
  NotificationsRemoteDataSource(super.api, super.cache);

  Future<List<AppNotification>> notifications({
    bool? unread,
    int limit = CachedRemoteSource.defaultLimit,
  }) async => (await listGet(
    '/api/notifications',
    query: {'unread': unread?.toString()},
    keys: ['notifications'],
    limit: limit,
  )).map(appNotificationFromJson).toList();

  Future<void> markRead(List<String> ids) =>
      api.post('/api/notifications/read', body: {'ids': ids});

  /// Server-side unread total from the notifications envelope
  /// (`{page, limit, total, unread, items}`), or null when the backend omits it.
  Future<int?> unreadTotal() async {
    final m = J.obj(await cachedGet('/api/notifications', query: {'limit': 1}));
    return unreadFromEnvelope(m);
  }

  Future<void> registerDevice(String token, String platform) =>
      api.post('/api/devices', body: {'token': token, 'platform': platform});
}
