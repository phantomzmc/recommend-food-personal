import '../../../domain/entities/user.dart';
import '../../models/user_model.dart';
import 'api_client.dart';

abstract class UserRemoteDataSource {
  Future<UserModel> createUser(
      {required String email, required String password});
  Future<Map<String, dynamic>> loginUser(
      {required String email, required String password});
  Future<UserModel> getUser(String userId);
  Future<UserProfileModel> createProfile({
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
  Future<UserProfileModel> getProfile(String userId);
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final ApiClient apiClient;

  UserRemoteDataSourceImpl(this.apiClient);

  @override
  Future<UserModel> createUser(
      {required String email, required String password}) async {
    final response = await apiClient.post('/users/register', data: {
      'email': email,
      'password': password,
    });

    return UserModel.fromJson(response.data['user']);
  }

  @override
  Future<Map<String, dynamic>> loginUser(
      {required String email, required String password}) async {
    final response = await apiClient.post('/users/login', data: {
      'email': email,
      'password': password,
    });

    return {
      'user': UserModel.fromJson(response.data['user']),
      'token': response.data['token'],
    };
  }

  @override
  Future<UserModel> getUser(String userId) async {
    final response = await apiClient.get('/users/$userId');
    return UserModel.fromJson(response.data);
  }

  @override
  Future<UserProfileModel> createProfile({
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
    final response = await apiClient.post('/users/$userId/profile', data: {
      'user_id': userId,
      'age': age,
      'gender': gender,
      'height': height,
      'weight': weight,
      'activity_level': activityLevel,
      'dietary_preferences': dietaryPreferences,
      'allergies': allergies,
      'cultural_preferences': culturalPreferences,
      'health_goals': healthGoals,
    });

    return UserProfileModel.fromJson(response.data);
  }

  @override
  Future<UserProfileModel> getProfile(String userId) async {
    final response = await apiClient.get('/users/$userId/profile');
    return UserProfileModel.fromJson(response.data);
  }
}
