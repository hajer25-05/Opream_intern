import '../../../../core/network/cached_remote_source.dart';
import '../../../../core/network/json.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_thread.dart';
import '../models/chat_models.dart';

class ChatRemoteDataSource extends CachedRemoteSource {
  ChatRemoteDataSource(super.api, super.cache);

  Future<List<ChatThread>> threads({
    int limit = CachedRemoteSource.defaultLimit,
  }) async => (await listGet(
    '/api/threads',
    keys: ['threads'],
    limit: limit,
  )).map(chatThreadFromJson).toList();

  /// `POST /api/threads` answers only `{id, restricted, isTicket}`; the
  /// requested subject is filled in so the returned thread is displayable.
  Future<ChatThread> createThread({
    required List<String> participantIds,
    required String subject,
  }) async {
    final res = await api.post(
      '/api/threads',
      body: {
        'participantIds': participantIds,
        'subject': subject,
        'isTicket': false,
      },
    );
    return chatThreadFromJson({
      'subject': subject,
      'participants': participantIds,
      ...J.obj(res, ['thread']),
    });
  }

  /// Messages, oldest → newest. The endpoint returns `{items}` without paging.
  Future<List<ChatMessage>> messages(String threadId) async => J
      .list(await api.get('/api/threads/$threadId/messages'), ['messages'])
      .map(chatMessageFromJson)
      .toList();

  Future<void> sendMessage(String threadId, String body) =>
      api.post('/api/threads/$threadId/messages', body: {'body': body});
}
