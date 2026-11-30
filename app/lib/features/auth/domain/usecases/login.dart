import '../../../../core/error/app_exception.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

/// Thrown when an account that is neither a student nor a mentor signs in.
class UnsupportedRoleException extends AppException {
  UnsupportedRoleException()
    : super(
        'This app is for students and mentors. Please use the web dashboard.',
      );
}

/// Signs in, resolves the full profile (falling back to the login payload) and
/// remembers the user for offline start. Throws [AppException] on failure.
class Login {
  const Login(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final fromLogin = await _repository.signIn(
      account: email,
      password: password,
      rememberMe: rememberMe,
    );
    AppUser user;
    try {
      user = await _repository.currentUser();
    } on AppException {
      if (fromLogin == null) rethrow;
      user = fromLogin;
    }
    if (user.role == UserRole.unsupported) {
      await _repository.clearSession();
      throw UnsupportedRoleException();
    }
    await _repository.rememberUser(user);
    return user;
  }
}
