import '../entities/user.dart';

abstract class UserRepository {
  Future<User> createUser({required String email, required String password});
  Future<Map<String, dynamic>> loginUser(
      {required String email, required String password});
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
}
