import '../../../../core/network/api_exception.dart';
import '../../../../core/network/json.dart';
import '../../domain/entities/app_user.dart';
import 'app_user_model.dart';

/// `POST /api/auth/login` body: tokens (top level or under `tokens`) and an
/// optional embedded user.
class LoginResponseModel {
  LoginResponseModel({required this.accessToken, this.refreshToken, this.user});

  final String accessToken;
  final String? refreshToken;
  final AppUser? user;

  factory LoginResponseModel.fromJson(dynamic res) {
    final body = J.obj(res);
    final tokens = J.child(body, ['tokens']) ?? body;
    final access = J.strOrNull(tokens, [
      'accessToken',
      'access_token',
      'token',
      'jwt',
    ]);
    if (access == null) throw ApiException('Unexpected server response.');
    final userJson = J.child(body, ['user', 'account', 'profile']);
    return LoginResponseModel(
      accessToken: access,
      refreshToken: J.strOrNull(tokens, ['refreshToken', 'refresh_token']),
      user: userJson == null ? null : appUserFromJson(userJson),
    );
  }
}
