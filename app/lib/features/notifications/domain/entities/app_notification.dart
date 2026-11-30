/// An in-app notification (`GET /api/notifications` item).
class AppNotification {
  AppNotification({
    required this.id,
    required this.title,
    this.body = '',
    this.createdAt,
    this.read = false,
    this.type = '',
    this.link,
    this.category = '',
    this.readAt,
    this.critical = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime? createdAt;
  final bool read;

  /// Same as [category] for the real API (`type`/`kind` on other shapes).
  final String type;

  /// In-app deep link, e.g. `/threads/<id>` for message notifications.
  final String? link;

  /// e.g. `message`.
  final String category;
  final DateTime? readAt;

  /// High-priority notification (show emphasised).
  final bool critical;

  /// Thread id when [link] is `/threads/<id>`.
  String? get threadId {
    final m = RegExp(r'/threads/([^/?#]+)').firstMatch(link ?? '');
    return m?.group(1);
  }
}
