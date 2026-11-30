import '../repositories/chat_repository.dart';

class SendMessage {
  const SendMessage(this._repository);

  final ChatRepository _repository;

  Future<void> call(String threadId, String body) =>
      _repository.sendMessage(threadId, body);
}
