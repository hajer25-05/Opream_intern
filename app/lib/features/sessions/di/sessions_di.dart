import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../data/datasources/sessions_remote_data_source.dart';
import '../data/repositories/sessions_repository_impl.dart';
import '../domain/repositories/sessions_repository.dart';
import '../domain/usecases/cancel_session.dart';
import '../domain/usecases/create_session.dart';
import '../domain/usecases/get_sessions.dart';
import '../domain/usecases/update_session.dart';

final sessionsRemoteDataSourceProvider = Provider(
  (ref) => SessionsRemoteDataSource(
    ref.watch(apiClientProvider),
    ref.watch(jsonCacheProvider),
  ),
);

final sessionsRepositoryProvider = Provider<SessionsRepository>(
  (ref) => SessionsRepositoryImpl(ref.watch(sessionsRemoteDataSourceProvider)),
);

final getSessionsProvider = Provider(
  (ref) => GetSessions(ref.watch(sessionsRepositoryProvider)),
);
final createSessionProvider = Provider(
  (ref) => CreateSession(ref.watch(sessionsRepositoryProvider)),
);
final updateSessionProvider = Provider(
  (ref) => UpdateSession(ref.watch(sessionsRepositoryProvider)),
);
final cancelSessionProvider = Provider(
  (ref) => CancelSession(ref.watch(sessionsRepositoryProvider)),
);
