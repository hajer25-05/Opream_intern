/// A conversation. The real thread list has NO participants and NO
/// last-message preview — [participants] / [lastMessage] stay empty unless a
/// richer payload provides them.
class ChatThread {
  ChatThread({
    required this.id,
    required this.subject,
    this.lastMessage,
    this.updatedAt,
    this.participants = const [],
    this.unread = 0,
    this.restricted = false,
    this.isTicket = false,
    this.ticketStatus,
    this.lastMessageAt,
    this.createdAt,
    this.participantIds = const [],
  });

  final String id;
  final String subject;
  final String? lastMessage;

  /// Last activity: `updatedAt`, else `lastMessageAt`, else `createdAt`.
  final DateTime? updatedAt;

  /// Participant display names (only when the payload embeds participant objects).
  final List<String> participants;
  final int unread;

  /// Thread is read-only for the current user.
  final bool restricted;
  final bool isTicket;

  /// Ticket state for support tickets; null for normal threads.
  final String? ticketStatus;
  final DateTime? lastMessageAt;
  final DateTime? createdAt;

  /// Participant user ids.
  final List<String> participantIds;
}
