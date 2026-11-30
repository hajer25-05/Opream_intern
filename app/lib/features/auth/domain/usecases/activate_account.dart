import '../repositories/auth_repository.dart';

class ActivateAccount {
  const ActivateAccount(this._repository);

  final AuthRepository _repository;

  Future<void> call({required String token, required String password}) =>
      _repository.activate(token: token, password: password);
}
