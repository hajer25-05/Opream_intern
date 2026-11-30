import '../../../../core/network/cached_remote_source.dart';
import '../../domain/entities/application.dart';
import '../../domain/entities/interview.dart';
import '../../domain/entities/offer.dart';
import '../models/application_models.dart';

class ApplicationsRemoteDataSource extends CachedRemoteSource {
  ApplicationsRemoteDataSource(super.api, super.cache);

  Future<List<Application>> myApplications({
    int limit = CachedRemoteSource.defaultLimit,
  }) async {
    final items = await listGet(
      '/api/applications/mine',
      keys: ['applications'],
      limit: limit,
    );
    return items.map(applicationFromJson).toList();
  }

  Future<void> withdraw(String applicationId) =>
      api.post('/api/applications/$applicationId/withdraw');

  Future<List<Offer>> myOffers({
    int limit = CachedRemoteSource.defaultLimit,
  }) async => (await listGet(
    '/api/offers/mine',
    keys: ['offers'],
    limit: limit,
  )).map(offerFromJson).toList();

  Future<void> acceptOffer(String id) => api.post('/api/offers/$id/accept');

  Future<void> declineOffer(String id) => api.post('/api/offers/$id/decline');

  Future<List<Interview>> interviews({
    String? status,
    int limit = CachedRemoteSource.defaultLimit,
  }) async => (await listGet(
    '/api/interviews',
    query: {'status': status},
    keys: ['interviews'],
    limit: limit,
  )).map(interviewFromJson).toList();

  Future<void> confirmInterview(String id) =>
      api.post('/api/interviews/$id/confirm');

  Future<void> requestReschedule(
    String id,
    DateTime proposedAt,
    String reason,
  ) => api.post(
    '/api/interviews/$id/reschedule-request',
    body: {
      'proposedAt': proposedAt.toUtc().toIso8601String(),
      'reason': reason,
    },
  );
}
