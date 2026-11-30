import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_thread.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_data_source.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(this._remote);

  final ChatRemoteDataSource _remote;

  @override
  Future<List<ChatThread>> getThreads() => _remote.threads();

  @override
  Future<List<ChatMessage>> getMessages(String threadId) =>
      _remote.messages(threadId);

  @override
  Future<void> sendMessage(String threadId, String body) =>
      _remote.sendMessage(threadId, body);

  @override
  Future<ChatThread> createThread({
    required List<String> participantIds,
    required String subject,
  }) => _remote.createThread(participantIds: participantIds, subject: subject);
}
