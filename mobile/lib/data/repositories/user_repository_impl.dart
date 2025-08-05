import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/local/auth_local_datasource.dart';
import '../datasources/remote/user_remote_datasource.dart';
import '../models/user_model.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  UserRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<AuthResult> register({
    required String email,
    required String password,
  }) async {
    final result = await remoteDataSource.register(
      email: email,
      password: password,
    );

    await _saveAuthData(result);
    return result;
  }

  @override
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final result = await remoteDataSource.login(
      email: email,
      password: password,
    );

    await _saveAuthData(result);
    return result;
  }

  @override
  Future<void> logout() async {
    await localDataSource.clearTokens();
  }

  @override
  Future<AuthResult> refreshToken() async {
    final refreshToken = await localDataSource.getRefreshToken();
    if (refreshToken == null) {
      throw Exception('No refresh token available');
    }

    final result = await remoteDataSource.refreshToken(refreshToken);

    await localDataSource.saveTokens(
      token: result.token,
      refreshToken: result.refreshToken,
    );

    return result;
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
    final profileModel = UserProfileModel(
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
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    return await remoteDataSource.createProfile(profileModel);
  }

  @override
  Future<UserProfile> getProfile(String userId) async {
    return await remoteDataSource.getProfile(userId);
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    final profileModel = UserProfileModel(
      userId: profile.userId,
      age: profile.age,
      gender: profile.gender,
      height: profile.height,
      weight: profile.weight,
      activityLevel: profile.activityLevel,
      dietaryPreferences: profile.dietaryPreferences,
      allergies: profile.allergies,
      culturalPreferences: profile.culturalPreferences,
      healthGoals: profile.healthGoals,
      createdAt: profile.createdAt,
      updatedAt: profile.updatedAt,
    );

    return await remoteDataSource.updateProfile(profileModel);
  }

  @override
  Future<bool> isLoggedIn() async {
    return await localDataSource.hasValidTokens();
  }

  @override
  Future<String?> getCurrentUserId() async {
    return await localDataSource.getUserId();
  }

  Future<void> _saveAuthData(AuthResult result) async {
    await Future.wait([
      localDataSource.saveTokens(
        token: result.token,
        refreshToken: result.refreshToken,
      ),
      localDataSource.saveUserId(result.user.id),
    ]);
  }
}
