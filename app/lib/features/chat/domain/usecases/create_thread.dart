import '../entities/chat_thread.dart';
import '../repositories/chat_repository.dart';

class CreateThread {
  const CreateThread(this._repository);

  final ChatRepository _repository;

  Future<ChatThread> call({
    required List<String> participantIds,
    required String subject,
  }) => _repository.createThread(
    participantIds: participantIds,
    subject: subject,
  );
}
