import '../../../../core/network/cached_remote_source.dart';
import '../../../../core/network/json.dart';
import '../../domain/entities/placement.dart';
import '../models/placement_models.dart';

class PlacementsRemoteDataSource extends CachedRemoteSource {
  PlacementsRemoteDataSource(super.api, super.cache);

  /// A student's own placements.
  Future<List<Placement>> myPlacements({
    int limit = CachedRemoteSource.defaultLimit,
  }) async => (await listGet(
    '/api/placements',
    keys: ['placements'],
    limit: limit,
  )).map(placementFromJson).toList();

  /// A mentor's placements.
  Future<List<Placement>> placements({
    String? status,
    int limit = CachedRemoteSource.defaultLimit,
  }) async => (await listGet(
    '/api/placements',
    query: {'status': status},
    keys: ['placements'],
    limit: limit,
  )).map(placementFromJson).toList();

  Future<Placement> placement(String id) async => placementFromJson(
    J.obj(await cachedGet('/api/placements/$id'), ['placement']),
  );

  Future<double?> computeEvaluation(String placementId) async {
    final res = await api.post(
      '/api/placements/$placementId/evaluation/compute',
    );
    final j = res is Map
        ? J.obj(res, ['evaluation'])
        : const <String, dynamic>{};
    return J.numberOrNull(j, [
      'finalScore',
      'score',
      'total',
      'totalScore',
      'computedScore',
    ]);
  }

  Future<void> reportViolation(
    String placementId, {
    required String severity,
    required String description,
  }) => api.post(
    '/api/placements/$placementId/violations',
    body: {'severity': severity, 'description': description},
  );
}
