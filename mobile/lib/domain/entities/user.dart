import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String email;
  final DateTime createdAt;
  final DateTime updatedAt;
  final UserProfile? profile;

  const User({
    required this.id,
    required this.email,
    required this.createdAt,
    required this.updatedAt,
    this.profile,
  });

  @override
  List<Object?> get props => [id, email, createdAt, updatedAt, profile];
}

class UserProfile extends Equatable {
  final String userId;
  final int age;
  final String gender;
  final double height;
  final double weight;
  final String activityLevel;
  final List<String> dietaryPreferences;
  final List<String> allergies;
  final List<String> culturalPreferences;
  final List<String> healthGoals;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserProfile({
    required this.userId,
    required this.age,
    required this.gender,
    required this.height,
    required this.weight,
    required this.activityLevel,
    required this.dietaryPreferences,
    required this.allergies,
    required this.culturalPreferences,
    required this.healthGoals,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object> get props => [
        userId,
        age,
        gender,
        height,
        weight,
        activityLevel,
        dietaryPreferences,
        allergies,
        culturalPreferences,
        healthGoals,
        createdAt,
        updatedAt,
      ];
}
