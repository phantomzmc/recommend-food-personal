import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/remote/user_remote_datasource.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remoteDataSource;

  UserRepositoryImpl(this.remoteDataSource);

  @override
  Future<User> createUser(
      {required String email, required String password}) async {
    return await remoteDataSource.createUser(email: email, password: password);
  }

  @override
  Future<Map<String, dynamic>> loginUser(
      {required String email, required String password}) async {
    return await remoteDataSource.loginUser(email: email, password: password);
  }

  @override
  Future<User> getUser(String userId) async {
    return await remoteDataSource.getUser(userId);
  }

  @override
  Future<UserProfile> createProfile({
    required String userId,
    required int age,
    required String gender,
    required double height,
    required double weight,
    required String activityLevel,
    required List<String> dietaryPreferences,
    required List<String> allergies,
    required List<String> culturalPreferences,
    required List<String> healthGoals,
  }) async {
    return await remoteDataSource.createProfile(
      userId: userId,
      age: age,
      gender: gender,
      height: height,
      weight: weight,
      activityLevel: activityLevel,
      dietaryPreferences: dietaryPreferences,
      allergies: allergies,
      culturalPreferences: culturalPreferences,
      healthGoals: healthGoals,
    );
  }

  @override
  Future<UserProfile> getProfile(String userId) async {
    return await remoteDataSource.getProfile(userId);
  }
}
