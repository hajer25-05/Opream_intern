import '../../../../core/network/cached_remote_source.dart';
import '../../../../core/network/json.dart';
import '../../domain/entities/opportunity.dart';
import '../models/opportunity_model.dart';

class InternshipsRemoteDataSource extends CachedRemoteSource {
  InternshipsRemoteDataSource(super.api, super.cache);

  Future<List<Opportunity>> opportunities({
    String? status,
    String? seasonId,
    int limit = CachedRemoteSource.defaultLimit,
  }) async {
    final items = await listGet(
      '/api/opportunities',
      query: {'status': status, 'seasonId': seasonId},
      keys: ['opportunities'],
      limit: limit,
    );
    return items.map(opportunityFromJson).toList();
  }

  Future<Opportunity> opportunity(String id) async => opportunityFromJson(
    J.obj(await cachedGet('/api/opportunities/$id'), ['opportunity']),
  );

  Future<void> apply(String opportunityId, {String? trackId}) => api.post(
    '/api/opportunities/$opportunityId/apply',
    body: {
      'opportunityId': opportunityId,
      if (trackId != null && trackId.isNotEmpty) 'trackId': trackId,
    },
  );
}
