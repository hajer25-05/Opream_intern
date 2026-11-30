import '../repositories/auth_repository.dart';

class ResetPassword {
  const ResetPassword(this._repository);

  final AuthRepository _repository;

  Future<void> call({required String token, required String password}) =>
      _repository.resetPassword(token: token, password: password);
}
