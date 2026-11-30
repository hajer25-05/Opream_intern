import '../../domain/entities/training_session.dart';
import '../../domain/repositories/sessions_repository.dart';
import '../datasources/sessions_remote_data_source.dart';

class SessionsRepositoryImpl implements SessionsRepository {
  SessionsRepositoryImpl(this._remote);

  final SessionsRemoteDataSource _remote;

  @override
  Future<List<TrainingSession>> getSessions({
    String? placementId,
    DateTime? from,
    DateTime? to,
  }) => _remote.sessions(placementId: placementId, from: from, to: to);

  @override
  Future<void> createSession({
    required String title,
    String? type,
    required DateTime start,
    required DateTime end,
    String? placementId,
    SessionGeofence geofence = const SessionGeofence(),
  }) => _remote.createSession({
    'placementId': ?placementId,
    'title': title,
    'type': ?type,
    'startTime': start.toUtc().toIso8601String(),
    'endTime': end.toUtc().toIso8601String(),
    'branchId': ?geofence.branchId,
    'latitude': ?geofence.latitude,
    'longitude': ?geofence.longitude,
    'radius': ?geofence.radius,
  });

  @override
  Future<void> updateSession(
    String id, {
    DateTime? start,
    DateTime? end,
    String? description,
  }) => _remote.updateSession(id, {
    if (start != null) 'startTime': start.toUtc().toIso8601String(),
    if (end != null) 'endTime': end.toUtc().toIso8601String(),
    'description': ?description,
  });

  @override
  Future<void> cancelSession(String id, String reason) =>
      _remote.cancelSession(id, reason);
}
