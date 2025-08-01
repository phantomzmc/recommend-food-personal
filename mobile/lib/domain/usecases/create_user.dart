import '../entities/user.dart';
import '../repositories/user_repository.dart';

class CreateUser {
  final UserRepository repository;

  CreateUser(this.repository);

  Future<User> call({required String email, required String password}) async {
    return await repository.createUser(email: email, password: password);
  }
}
