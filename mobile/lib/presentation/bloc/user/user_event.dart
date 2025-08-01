import 'package:equatable/equatable.dart';

abstract class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object> get props => [];
}

class CreateUserEvent extends UserEvent {
  final String email;
  final String password;

  const CreateUserEvent({required this.email, required this.password});

  @override
  List<Object> get props => [email, password];
}

class LoginUserEvent extends UserEvent {
  final String email;
  final String password;

  const LoginUserEvent({required this.email, required this.password});

  @override
  List<Object> get props => [email, password];
}

class GetUserEvent extends UserEvent {
  final String userId;

  const GetUserEvent({required this.userId});

  @override
  List<Object> get props => [userId];
}

class CreateProfileEvent extends UserEvent {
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

  const CreateProfileEvent({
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
      ];
}

class GetProfileEvent extends UserEvent {
  final String userId;

  const GetProfileEvent({required this.userId});

  @override
  List<Object> get props => [userId];
}
