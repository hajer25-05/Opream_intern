import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';

class GetMessages {
  const GetMessages(this._repository);

  final ChatRepository _repository;

  Future<List<ChatMessage>> call(String threadId) =>
      _repository.getMessages(threadId);
}
