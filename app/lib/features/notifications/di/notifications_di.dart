import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../data/datasources/notifications_remote_data_source.dart';
import '../data/repositories/notifications_repository_impl.dart';
import '../domain/repositories/notifications_repository.dart';
import '../domain/usecases/get_notifications.dart';
import '../domain/usecases/get_unread_count.dart';
import '../domain/usecases/mark_notifications_read.dart';

final notificationsRemoteDataSourceProvider = Provider(
  (ref) => NotificationsRemoteDataSource(
    ref.watch(apiClientProvider),
    ref.watch(jsonCacheProvider),
  ),
);

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepositoryImpl(
    ref.watch(notificationsRemoteDataSourceProvider),
  ),
);

final getNotificationsProvider = Provider(
  (ref) => GetNotifications(ref.watch(notificationsRepositoryProvider)),
);
final getUnreadCountProvider = Provider(
  (ref) => GetUnreadCount(ref.watch(notificationsRepositoryProvider)),
);
final markNotificationsReadProvider = Provider(
  (ref) => MarkNotificationsRead(ref.watch(notificationsRepositoryProvider)),
);
