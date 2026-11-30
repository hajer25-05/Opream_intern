import '../../../../core/network/api_client.dart';
import '../../../../core/network/json.dart';
import '../../domain/entities/app_user.dart';
import '../models/app_user_model.dart';
import '../models/login_response_model.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this.api);

  final ApiClient api;

  Future<LoginResponseModel> login({
    required String account,
    required String password,
    required bool rememberMe,
  }) async {
    final res = await api.post(
      '/api/auth/login',
      body: {
        'account': account.trim(),
        'password': password,
        'rememberMe': rememberMe,
      },
      auth: false,
    );
    return LoginResponseModel.fromJson(res);
  }

  Future<AppUser> me() async =>
      appUserFromJson(J.obj(await api.get('/api/auth/me')));

  Future<void> logout(String? refreshToken) async {
    if (refreshToken == null) return;
    try {
      await api.post(
        '/api/auth/logout',
        body: {'refreshToken': refreshToken},
        auth: false,
      );
    } catch (_) {}
  }

  Future<void> forgotPassword(String email) => api.post(
    '/api/auth/forgot-password',
    body: {'account': email.trim(), 'email': email.trim()},
    auth: false,
  );

  Future<void> resetPassword({
    required String token,
    required String password,
  }) => api.post(
    '/api/auth/reset-password',
    body: {'token': token, 'password': password, 'confirmPassword': password},
    auth: false,
  );

  Future<void> activate({required String token, required String password}) =>
      api.post(
        '/api/auth/activate',
        body: {
          'token': token,
          'password': password,
          'confirmPassword': password,
        },
        auth: false,
      );

  /// Called by [ApiClient] when the refresh token is rejected.
  set onSessionExpired(void Function()? handler) =>
      api.onSessionExpired = handler;
}
