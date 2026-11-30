import '../../../../core/network/cached_remote_source.dart';
import '../../../../core/network/json.dart';
import '../../domain/entities/branch.dart';
import '../../domain/entities/season.dart';
import '../models/organization_models.dart';

class OrganizationRemoteDataSource extends CachedRemoteSource {
  OrganizationRemoteDataSource(super.api, super.cache);

  /// Seasons (`{page, limit, total, items}`).
  Future<List<Season>> seasons({
    String? status,
    int limit = CachedRemoteSource.defaultLimit,
  }) async => (await listGet(
    '/api/seasons',
    query: {'status': status},
    keys: ['seasons'],
    limit: limit,
  )).map(seasonFromJson).toList();

  /// Company branches (`{items}`, no paging).
  Future<List<Branch>> branches({String? companyId}) async => J
      .list(await cachedGet('/api/branches', query: {'companyId': companyId}), [
        'branches',
      ])
      .map(branchFromJson)
      .toList();
}
