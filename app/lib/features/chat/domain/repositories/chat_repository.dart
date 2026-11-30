import '../entities/chat_message.dart';
import '../entities/chat_thread.dart';

abstract interface class ChatRepository {
  Future<List<ChatThread>> getThreads();

  /// Messages, oldest → newest.
  Future<List<ChatMessage>> getMessages(String threadId);

  Future<void> sendMessage(String threadId, String body);

  Future<ChatThread> createThread({
    required List<String> participantIds,
    required String subject,
  });
}
