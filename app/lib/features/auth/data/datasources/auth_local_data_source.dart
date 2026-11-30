import '../../../../core/storage/json_cache.dart';
import '../../../../core/storage/token_store.dart';
import '../../domain/entities/app_user.dart';

/// Tokens (secure storage) plus the last signed-in user's role and name
/// (for offline start-up).
class AuthLocalDataSource {
  AuthLocalDataSource(this.tokens, this.cache);

  final TokenStore tokens;
  final JsonCache cache;

  static const _kRole = 'lastUserRole';
  static const _kName = 'lastUserName';

  Future<bool> hasAccessToken() async {
    await tokens.load();
    return tokens.accessToken != null;
  }

  String? get refreshToken => tokens.refreshToken;

  Future<void> saveTokens({
    required String access,
    String? refresh,
    required bool persist,
  }) => tokens.save(access: access, refresh: refresh, persist: persist);

  Future<void> clear() async {
    await tokens.clear();
    await cache.clear();
  }

  Future<void> rememberUser(AppUser user) async {
    await cache.writeString(_kRole, user.rawRole);
    await cache.writeString(_kName, user.fullName);
  }

  AppUser? lastKnownUser() {
    final cachedRole = cache.readString(_kRole);
    final cachedName = cache.readString(_kName) ?? '';
    if (cachedRole == null) return null;
    final parts = cachedName.split(' ');
    return AppUser(
      id: '',
      firstName: parts.first,
      lastName: parts.length > 1 ? parts.sublist(1).join(' ') : '',
      email: '',
      role: UserRole.parse(cachedRole),
      rawRole: cachedRole,
    );
  }
}
