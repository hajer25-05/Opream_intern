import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../data/datasources/auth_local_data_source.dart';
import '../data/datasources/auth_remote_data_source.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/usecases/activate_account.dart';
import '../domain/usecases/clear_session.dart';
import '../domain/usecases/forgot_password.dart';
import '../domain/usecases/get_current_user.dart';
import '../domain/usecases/login.dart';
import '../domain/usecases/logout.dart';
import '../domain/usecases/reset_password.dart';
import '../domain/usecases/restore_session.dart';
import '../domain/usecases/watch_session_expiry.dart';

final authRemoteDataSourceProvider = Provider(
  (ref) => AuthRemoteDataSource(ref.watch(apiClientProvider)),
);

final authLocalDataSourceProvider = Provider(
  (ref) => AuthLocalDataSource(
    ref.watch(tokenStoreProvider),
    ref.watch(jsonCacheProvider),
  ),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    ref.watch(authRemoteDataSourceProvider),
    ref.watch(authLocalDataSourceProvider),
  ),
);

final loginProvider = Provider(
  (ref) => Login(ref.watch(authRepositoryProvider)),
);
final logoutProvider = Provider(
  (ref) => Logout(ref.watch(authRepositoryProvider)),
);
final clearSessionProvider = Provider(
  (ref) => ClearSession(ref.watch(authRepositoryProvider)),
);
final getCurrentUserProvider = Provider(
  (ref) => GetCurrentUser(ref.watch(authRepositoryProvider)),
);
final restoreSessionProvider = Provider(
  (ref) => RestoreSession(ref.watch(authRepositoryProvider)),
);
final watchSessionExpiryProvider = Provider(
  (ref) => WatchSessionExpiry(ref.watch(authRepositoryProvider)),
);
final forgotPasswordProvider = Provider(
  (ref) => ForgotPassword(ref.watch(authRepositoryProvider)),
);
final activateAccountProvider = Provider(
  (ref) => ActivateAccount(ref.watch(authRepositoryProvider)),
);
final resetPasswordProvider = Provider(
  (ref) => ResetPassword(ref.watch(authRepositoryProvider)),
);
