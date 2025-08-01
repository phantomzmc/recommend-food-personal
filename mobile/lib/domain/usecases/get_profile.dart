import '../entities/user.dart';
import '../repositories/user_repository.dart';

class GetProfile {
  final UserRepository repository;

  GetProfile(this.repository);

  Future<UserProfile> call(String userId) async {
    return await repository.getProfile(userId);
  }
}
