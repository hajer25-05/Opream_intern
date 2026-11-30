import '../storage/json_cache.dart';
import 'api_client.dart';
import 'api_exception.dart';
import 'json.dart';

/// Base for remote data sources: GET with offline fallback to the last cached
/// response, and complete (multi-page) list GETs.
abstract class CachedRemoteSource {
  CachedRemoteSource(this.api, this.cache);

  final ApiClient api;
  final JsonCache cache;

  Future<dynamic> cachedGet(
    String path, {
    Map<String, dynamic>? query,
    String? cacheKey,
  }) async {
    final key = cacheKey ?? '$path?${query ?? ''}';
    try {
      final data = await api.get(path, query: query);
      await cache.write(key, data);
      return data;
    } on ApiException catch (e) {
      if (e.isNetwork || e.code == 'OFFLINE') {
        final cached = cache.read(key);
        if (cached != null) return cached;
      }
      rethrow;
    }
  }

  /// Default page size for list calls. The backend pages every list
  /// (`{page, limit, total, items}`, 20 per page by default).
  static const defaultLimit = 100;

  /// GETs a complete list: asks for [limit] items, follows further pages when
  /// the server caps the page size below `total` (at most [maxPages]), and
  /// retries without `limit` if the server rejects it (400/422).
  Future<List<Json>> listGet(
    String path, {
    Map<String, dynamic>? query,
    List<String> keys = const [],
    int limit = defaultLimit,
    int maxPages = 10,
  }) async {
    final base = {...?query};
    dynamic first;
    try {
      first = await cachedGet(path, query: {...base, 'limit': limit});
    } on ApiException catch (e) {
      if (e.statusCode != 400 && e.statusCode != 422) rethrow;
      first = await cachedGet(path, query: base.isEmpty ? null : base);
    }
    final items = J.list(first, keys).toList();
    final total = J.total(first);
    if (total == null || items.isEmpty || items.length >= total) return items;
    final pageSize = items.length;
    for (var page = 2; page <= maxPages && items.length < total; page++) {
      final res = await cachedGet(
        path,
        query: {...base, 'limit': limit, 'page': page},
      );
      final more = J.list(res, keys);
      if (more.isEmpty) break;
      items.addAll(more);
      if (more.length < pageSize) break;
    }
    return items;
  }
}
