import '../repositories/user_repository.dart';

class LoginUser {
  final UserRepository repository;

  LoginUser(this.repository);

  Future<Map<String, dynamic>> call(
      {required String email, required String password}) async {
    return await repository.loginUser(email: email, password: password);
  }
}
