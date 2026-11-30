import '../entities/chat_thread.dart';
import '../repositories/chat_repository.dart';

class GetThreads {
  const GetThreads(this._repository);

  final ChatRepository _repository;

  Future<List<ChatThread>> call() => _repository.getThreads();
}
