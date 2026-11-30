import '../../../../core/network/cached_remote_source.dart';
import '../../domain/entities/training_session.dart';
import '../models/training_session_model.dart';

class SessionsRemoteDataSource extends CachedRemoteSource {
  SessionsRemoteDataSource(super.api, super.cache);

  Future<List<TrainingSession>> sessions({
    String? placementId,
    DateTime? from,
    DateTime? to,
    int limit = CachedRemoteSource.defaultLimit,
  }) async => (await listGet(
    '/api/sessions',
    query: {'placementId': placementId, 'from': from, 'to': to},
    keys: ['sessions'],
    limit: limit,
  )).map(trainingSessionFromJson).toList();

  Future<dynamic> createSession(Map<String, dynamic> body) =>
      api.post('/api/sessions', body: body);

  Future<dynamic> updateSession(String id, Map<String, dynamic> body) =>
      api.patch('/api/sessions/$id', body: body);

  Future<void> cancelSession(String id, String reason) =>
      api.post('/api/sessions/$id/cancel', body: {'reason': reason});
}
