/// A chat message. [senderId] is a bare user id (compare with `AppUser.id`).
class ChatMessage {
  ChatMessage({
    required this.id,
    required this.body,
    required this.senderId,
    this.senderName = '',
    this.createdAt,
    this.retracted = false,
  });

  final String id;
  final String body;
  final String senderId;
  final String senderName;
  final DateTime? createdAt;
  final bool retracted;

  bool isFrom(String? userId) =>
      userId != null && userId.isNotEmpty && senderId == userId;
}
