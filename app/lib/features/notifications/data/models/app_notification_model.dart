import '../../../../core/network/json.dart';
import '../../domain/entities/app_notification.dart';

/// `GET /api/notifications` item: `{id, category, title, body, link, readAt,
/// createdAt, critical}`.
AppNotification appNotificationFromJson(Json j) => AppNotification(
  id: J.id(j, ['notificationId']),
  title: J.str(j, ['title', 'subject', 'category', 'type'], 'Notification'),
  body: J.str(j, ['body', 'message', 'text', 'content']),
  createdAt: J.date(j, ['createdAt', 'sentAt', 'date']),
  read:
      J.boolean(j, ['read', 'isRead', 'seen']) || J.pick(j, ['readAt']) != null,
  type: J.str(j, ['category', 'type', 'kind']),
  link: J.strOrNull(j, ['link', 'url']),
  category: J.str(j, ['category', 'type', 'kind']),
  readAt: J.date(j, ['readAt']),
  critical: J.boolean(j, ['critical', 'isCritical', 'priority.critical']),
);

/// Reads `unread` (or `unreadCount`) from a notifications envelope
/// (`{page, limit, total, unread, items}`); null when absent.
int? unreadFromEnvelope(dynamic body) {
  final m = J.obj(body);
  if (J.pick(m, ['unread', 'unreadCount', 'meta.unread']) == null) return null;
  return J.integer(m, ['unread', 'unreadCount', 'meta.unread']);
}
