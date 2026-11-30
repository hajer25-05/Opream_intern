import '../entities/training_session.dart';
import '../repositories/sessions_repository.dart';

class GetSessions {
  const GetSessions(this._repository);

  final SessionsRepository _repository;

  Future<List<TrainingSession>> call({
    String? placementId,
    DateTime? from,
    DateTime? to,
  }) => _repository.getSessions(placementId: placementId, from: from, to: to);
}
