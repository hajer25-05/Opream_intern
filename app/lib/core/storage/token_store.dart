import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the JWT access token and rotating refresh token securely.
class TokenStore {
  TokenStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _kAccess = 'opream.accessToken';
  static const _kRefresh = 'opream.refreshToken';
  static const _kRemember = 'opream.rememberMe';

  String? _access;
  String? _refresh;
  bool _loaded = false;

  String? get accessToken => _access;

  String? get refreshToken => _refresh;

  Future<void> load() async {
    if (_loaded) return;
    try {
      _access = await _storage.read(key: _kAccess);
      _refresh = await _storage.read(key: _kRefresh);
    } catch (_) {
      // Secure storage can fail on some platforms (e.g. corrupted keystore).
      _access = null;
      _refresh = null;
    }
    _loaded = true;
  }

  Future<void> save({
    required String access,
    String? refresh,
    bool persist = true,
  }) async {
    _access = access;
    if (refresh != null) _refresh = refresh;
    _loaded = true;
    if (!persist) return;
    try {
      await _storage.write(key: _kAccess, value: access);
      if (refresh != null) await _storage.write(key: _kRefresh, value: refresh);
      await _storage.write(key: _kRemember, value: 'true');
    } catch (_) {}
  }

  Future<void> clear() async {
    _access = null;
    _refresh = null;
    try {
      await _storage.delete(key: _kAccess);
      await _storage.delete(key: _kRefresh);
      await _storage.delete(key: _kRemember);
    } catch (_) {}
  }
}
