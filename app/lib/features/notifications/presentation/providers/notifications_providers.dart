import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../di/notifications_di.dart';
import '../../domain/entities/app_notification.dart';

/// Notifications, newest first.
final notificationsProvider = FutureProvider.autoDispose<List<AppNotification>>(
  (ref) => ref.watch(getNotificationsProvider)(),
);

final unreadCountProvider = Provider.autoDispose<int>((ref) {
  final n = ref.watch(notificationsProvider);
  return n.maybeWhen(
    data: (l) => l.where((x) => !x.read).length,
    orElse: () => 0,
  );
});

/// Unread total reported by the backend envelope (covers more than the first
/// page of notifications). Null when the backend does not send it — callers
/// then fall back to [unreadCountProvider].
final notificationsUnreadTotalProvider = FutureProvider.autoDispose<int?>(
  (ref) => ref.watch(getUnreadCountProvider)(),
);
