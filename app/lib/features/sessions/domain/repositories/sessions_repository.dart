import '../entities/training_session.dart';

abstract interface class SessionsRepository {
  /// `GET /api/sessions`, optionally for one placement and/or a date window.
  Future<List<TrainingSession>> getSessions({
    String? placementId,
    DateTime? from,
    DateTime? to,
  });

  /// `POST /api/sessions`.
  Future<void> createSession({
    required String title,
    String? type,
    required DateTime start,
    required DateTime end,
    String? placementId,
    SessionGeofence geofence = const SessionGeofence(),
  });

  /// `PATCH /api/sessions/:id` with only the given fields.
  Future<void> updateSession(
    String id, {
    DateTime? start,
    DateTime? end,
    String? description,
  });

  /// `POST /api/sessions/:id/cancel`.
  Future<void> cancelSession(String id, String reason);
}
