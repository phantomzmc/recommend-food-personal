import '../entities/user.dart';
import '../repositories/user_repository.dart';

class CreateProfile {
  final UserRepository repository;

  CreateProfile(this.repository);

  Future<UserProfile> call({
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
    return await repository.createProfile(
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
}
