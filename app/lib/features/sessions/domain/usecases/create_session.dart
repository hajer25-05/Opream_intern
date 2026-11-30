import '../entities/training_session.dart';
import '../repositories/sessions_repository.dart';

class CreateSession {
  const CreateSession(this._repository);

  final SessionsRepository _repository;

  Future<void> call({
    required String title,
    String? type,
    required DateTime start,
    required DateTime end,
    String? placementId,
    SessionGeofence geofence = const SessionGeofence(),
  }) => _repository.createSession(
    title: title,
    type: type,
    start: start,
    end: end,
    placementId: placementId,
    geofence: geofence,
  );
}
