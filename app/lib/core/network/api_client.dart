import 'dart:async';

import 'package:dio/dio.dart';

import '../config.dart';
import '../storage/token_store.dart';
import 'api_exception.dart';
import 'json.dart';

/// Thin wrapper over Dio:
///  * adds the bearer token and the ngrok browser-warning bypass header,
///  * transparently refreshes the access token once on 401 (single-flight),
///  * converts every failure into a user-presentable [ApiException].
class ApiClient {
  ApiClient(this._tokens, {String? baseUrl})
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl ?? AppConfig.apiBaseUrl,
          connectTimeout: AppConfig.connectTimeout,
          receiveTimeout: AppConfig.receiveTimeout,
          headers: const {
            'Accept': 'application/json',
            'ngrok-skip-browser-warning': '1',
          },
        ),
      ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _tokens.accessToken;
          if (token != null && options.extra['noAuth'] != true) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (e, handler) async {
          final req = e.requestOptions;
          final canRefresh =
              e.response?.statusCode == 401 &&
              req.extra['noAuth'] != true &&
              req.extra['retried'] != true &&
              _tokens.refreshToken != null;
          if (canRefresh) {
            final ok = await _refresh();
            if (ok) {
              try {
                req.extra['retried'] = true;
                req.headers['Authorization'] = 'Bearer ${_tokens.accessToken}';
                final res = await _dio.fetch(req);
                return handler.resolve(res);
              } on DioException catch (e2) {
                return handler.next(e2);
              }
            }
            onSessionExpired?.call();
          }
          handler.next(e);
        },
      ),
    );
  }

  final Dio _dio;
  final TokenStore _tokens;
  Completer<bool>? _refreshing;

  /// Invoked when the refresh token is rejected; the auth layer logs out.
  void Function()? onSessionExpired;

  Dio get dio => _dio;

  Future<bool> _refresh() async {
    if (_refreshing != null) return _refreshing!.future;
    final c = Completer<bool>();
    _refreshing = c;
    try {
      final res = await _dio.post(
        '/api/auth/refresh',
        data: {'refreshToken': _tokens.refreshToken},
        options: Options(extra: {'noAuth': true}),
      );
      final body = J.obj(res.data);
      final tokens = J.child(body, ['tokens']) ?? body;
      final access = J.strOrNull(tokens, [
        'accessToken',
        'access_token',
        'token',
        'jwt',
      ]);
      final refresh = J.strOrNull(tokens, ['refreshToken', 'refresh_token']);
      if (access == null) {
        c.complete(false);
      } else {
        await _tokens.save(access: access, refresh: refresh);
        c.complete(true);
      }
    } catch (_) {
      c.complete(false);
    } finally {
      _refreshing = null;
    }
    return c.future;
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    bool auth = true,
  }) => _send(
    () => _dio.get(
      path,
      queryParameters: _clean(query),
      options: Options(extra: {'noAuth': !auth}),
    ),
  );

  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool auth = true,
  }) => _send(
    () => _dio.post(
      path,
      data: body ?? const <String, dynamic>{},
      queryParameters: _clean(query),
      options: Options(extra: {'noAuth': !auth}),
    ),
  );

  Future<dynamic> put(String path, {Object? body}) =>
      _send(() => _dio.put(path, data: body ?? const <String, dynamic>{}));

  Future<dynamic> patch(String path, {Object? body}) =>
      _send(() => _dio.patch(path, data: body ?? const <String, dynamic>{}));

  Future<dynamic> delete(String path) => _send(() => _dio.delete(path));

  Future<dynamic> _send(Future<Response<dynamic>> Function() call) async {
    try {
      final res = await call();
      final data = res.data;
      if (data is String && ApiException.isNgrokOfflinePage(data)) {
        throw ApiException(
          ApiException.offlineMessage,
          statusCode: res.statusCode,
          code: 'OFFLINE',
        );
      }
      return data;
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  static Map<String, dynamic>? _clean(Map<String, dynamic>? q) {
    if (q == null) return null;
    final out = <String, dynamic>{};
    q.forEach((k, v) {
      if (v == null) return;
      if (v is String && v.isEmpty) return;
      out[k] = v is DateTime ? v.toUtc().toIso8601String() : v;
    });
    return out;
  }
}
