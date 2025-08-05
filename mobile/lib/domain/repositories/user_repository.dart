import '../entities/user.dart';

abstract class UserRepository {
  Future<AuthResult> register({
    required String email,
    required String password,
  });

  Future<AuthResult> login({
    required String email,
    required String password,
  });

  Future<void> logout();

  Future<AuthResult> refreshToken();

  Future<User> getUser(String userId);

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
  });

  Future<UserProfile> getProfile(String userId);

  Future<UserProfile> updateProfile(UserProfile profile);

  Future<bool> isLoggedIn();

  Future<String?> getCurrentUserId();
}

class AuthResult {
  final User user;
  final String token;
  final String refreshToken;

  AuthResult({
    required this.user,
    required this.token,
    required this.refreshToken,
  });
}
