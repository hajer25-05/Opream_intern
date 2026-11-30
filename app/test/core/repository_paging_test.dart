// listGet: limit query param, follow-up pages when the server caps the page
// size, and the fallback when `limit` is rejected.
import 'package:flutter_test/flutter_test.dart';
import 'package:opream/core/network/api_client.dart';
import 'package:opream/core/network/api_exception.dart';
import 'package:opream/core/storage/token_store.dart';
import 'package:opream/core/storage/json_cache.dart';
import 'package:opream/features/placements/data/datasources/placements_remote_data_source.dart';
import 'package:opream/features/placements/data/repositories/placements_repository_impl.dart';
import 'package:opream/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:opream/features/internships/data/datasources/bookmarks_local_data_source.dart';
import 'package:opream/features/internships/data/datasources/internships_remote_data_source.dart';
import 'package:opream/features/internships/data/repositories/internships_repository_impl.dart';
import 'package:opream/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:opream/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:opream/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeApi extends ApiClient {
  _FakeApi(this.handler) : super(TokenStore(), baseUrl: 'http://test');
  final dynamic Function(String path, Map<String, dynamic>? query) handler;
  final calls = <Map<String, dynamic>?>[];

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query, bool auth = true}) async {
    calls.add(query);
    return handler(path, query);
  }
}

Map<String, dynamic> _page(int page, int size, int total) => {
      'page': page,
      'limit': size,
      'total': total,
      'items': [
        for (var i = (page - 1) * size; i < (page * size).clamp(0, total); i++)
          {'id': 'n$i', 'title': 'N$i', 'category': 'message', 'readAt': null}
      ],
    };

void main() {
  late JsonCache cache;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    cache = await JsonCache.create();
  });

  test('sends limit=100 by default and returns everything in one page', () async {
    final api = _FakeApi((p, q) => _page(1, 100, 30));
    final list = await NotificationsRepositoryImpl(NotificationsRemoteDataSource(api, cache)).getNotifications();
    expect(list, hasLength(30));
    expect(api.calls.single?['limit'], 100);
  });

  test('follows pages when the server caps the page size', () async {
    final api = _FakeApi((p, q) => _page((q?['page'] as int?) ?? 1, 20, 45));
    final list = await PlacementsRepositoryImpl(PlacementsRemoteDataSource(api, cache)).getPlacements();
    expect(list, hasLength(45));
    expect(api.calls.map((q) => q?['page']), [null, 2, 3]);
  });

  test('retries without limit when the server rejects it', () async {
    final api = _FakeApi((p, q) {
      if (q?['limit'] != null) throw ApiException('bad limit', statusCode: 400);
      return _page(1, 20, 3);
    });
    final list = await InternshipsRepositoryImpl(InternshipsRemoteDataSource(api, cache), BookmarksLocalDataSource(cache))
        .getOpportunities();
    expect(list, hasLength(3));
    expect(api.calls, hasLength(2));
  });

  test('unread total from envelope', () async {
    final api = _FakeApi((p, q) => {'page': 1, 'limit': 1, 'total': 9, 'unread': 4, 'items': []});
    expect(await NotificationsRepositoryImpl(NotificationsRemoteDataSource(api, cache)).getUnreadTotal(), 4);
  });

  test('createThread keeps the requested subject', () async {
    final api = _PostApi({'id': 't1', 'restricted': false, 'isTicket': false});
    final t = await ChatRepositoryImpl(ChatRemoteDataSource(api, cache)).createThread(participantIds: ['u2'], subject: 'Hello');
    expect(t.id, 't1');
    expect(t.subject, 'Hello');
    expect(t.participantIds, ['u2']);
  });
}

class _PostApi extends ApiClient {
  _PostApi(this.response) : super(TokenStore(), baseUrl: 'http://test');
  final dynamic response;

  @override
  Future<dynamic> post(String path, {Object? body, Map<String, dynamic>? query, bool auth = true}) async => response;
}
