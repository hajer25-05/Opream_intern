import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._local);

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  @override
  Future<bool> hasSession() => _local.hasAccessToken();

  @override
  Future<AppUser?> signIn({
    required String account,
    required String password,
    required bool rememberMe,
  }) async {
    final res = await _remote.login(
      account: account,
      password: password,
      rememberMe: rememberMe,
    );
    await _local.saveTokens(
      access: res.accessToken,
      refresh: res.refreshToken,
      persist: rememberMe,
    );
    return res.user;
  }

  @override
  Future<AppUser> currentUser() => _remote.me();

  @override
  Future<void> logout() => _remote.logout(_local.refreshToken);

  @override
  Future<void> clearSession() => _local.clear();

  @override
  Future<void> rememberUser(AppUser user) => _local.rememberUser(user);

  @override
  AppUser? lastKnownUser() => _local.lastKnownUser();

  @override
  void onSessionExpired(void Function() handler) =>
      _remote.onSessionExpired = handler;

  @override
  Future<void> forgotPassword(String email) => _remote.forgotPassword(email);

  @override
  Future<void> resetPassword({
    required String token,
    required String password,
  }) => _remote.resetPassword(token: token, password: password);

  @override
  Future<void> activate({required String token, required String password}) =>
      _remote.activate(token: token, password: password);
}
