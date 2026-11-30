import '../../../../core/storage/json_cache.dart';

/// Locally persisted bookmarks (no backend endpoint exists for saving
/// opportunities).
class BookmarksLocalDataSource {
  BookmarksLocalDataSource(this._cache);

  final JsonCache _cache;

  static const _key = 'bookmarks';

  Set<String> read() => _cache.readStrings(_key).toSet();

  Future<void> write(Set<String> ids) =>
      _cache.writeStrings(_key, ids.toList());
}
