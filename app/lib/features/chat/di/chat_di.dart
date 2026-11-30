import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../data/datasources/chat_remote_data_source.dart';
import '../data/repositories/chat_repository_impl.dart';
import '../domain/repositories/chat_repository.dart';
import '../domain/usecases/create_thread.dart';
import '../domain/usecases/get_messages.dart';
import '../domain/usecases/get_threads.dart';
import '../domain/usecases/send_message.dart';

final chatRemoteDataSourceProvider = Provider(
  (ref) => ChatRemoteDataSource(
    ref.watch(apiClientProvider),
    ref.watch(jsonCacheProvider),
  ),
);

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepositoryImpl(ref.watch(chatRemoteDataSourceProvider)),
);

final getThreadsProvider = Provider(
  (ref) => GetThreads(ref.watch(chatRepositoryProvider)),
);
final getMessagesProvider = Provider(
  (ref) => GetMessages(ref.watch(chatRepositoryProvider)),
);
final sendMessageProvider = Provider(
  (ref) => SendMessage(ref.watch(chatRepositoryProvider)),
);
final createThreadProvider = Provider(
  (ref) => CreateThread(ref.watch(chatRepositoryProvider)),
);
