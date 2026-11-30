import '../../../../core/network/json.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_thread.dart';

/// `GET /api/threads` item: `{id, subject, restricted, isTicket, ticketStatus,
/// lastMessageAt}`; participants may be bare ids or embedded objects.
ChatThread chatThreadFromJson(Json j) {
  final rawParts = J.pick(j, ['participants', 'participantIds', 'members']);
  final names = <String>[];
  final ids = <String>[];
  if (rawParts is List) {
    for (final p in rawParts) {
      if (p is String) {
        if (p.isNotEmpty) ids.add(p);
      } else if (p is Map) {
        final m = J.asJson(p);
        final id = J.ref(m, ['id', '_id', 'userId', 'user']);
        if (id != null) ids.add(id);
        final n = J.name(m, [
          'name',
          'fullName',
          'firstName',
          'user.name',
          'email',
          'account',
        ]);
        if (n.isNotEmpty) names.add(n);
      }
    }
  }
  return ChatThread(
    id: J.id(j, ['threadId']),
    subject: J.str(j, ['subject', 'title'], 'Conversation'),
    lastMessage: J.strOrNull(j, ['lastMessage.body', 'lastMessage', 'preview']),
    updatedAt: J.date(j, ['updatedAt', 'lastMessageAt', 'createdAt']),
    participants: names,
    unread: J.integer(j, ['unread', 'unreadCount']),
    restricted: J.boolean(j, ['restricted']),
    isTicket: J.boolean(j, ['isTicket']),
    ticketStatus: J.strOrNull(j, ['ticketStatus']),
    lastMessageAt: J.date(j, ['lastMessageAt']),
    createdAt: J.date(j, ['createdAt']),
    participantIds: ids,
  );
}

/// `GET /api/threads/:id/messages` item: `{id, sender, body, retracted,
/// createdAt}` — `sender` is a bare user id, there is no sender name.
ChatMessage chatMessageFromJson(Json j) => ChatMessage(
  id: J.id(j, ['messageId']),
  body: J.str(j, ['body', 'text', 'content']),
  // API returns `sender` as a bare user id string (or, if populated, an object).
  senderId: J.ref(j, ['senderId', 'sender', 'userId', 'from']) ?? '',
  senderName: J.name(j, [
    'sender.firstName',
    'sender.name',
    'sender.fullName',
    'senderName',
  ]),
  createdAt: J.date(j, ['createdAt', 'sentAt']),
  retracted: J.boolean(j, ['retracted', 'isRetracted']),
);
