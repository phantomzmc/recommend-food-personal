import 'package:dio/dio.dart';
import '../../models/user_model.dart';
import '../../../domain/repositories/user_repository.dart';

abstract class UserRemoteDataSource {
  Future<AuthResult> register({
    required String email,
    required String password,
  });

  Future<AuthResult> login({
    required String email,
    required String password,
  });

  Future<AuthResult> refreshToken(String refreshToken);

  Future<UserModel> getUser(String userId);

  Future<UserProfileModel> createProfile(UserProfileModel profile);

  Future<UserProfileModel> getProfile(String userId);

  Future<UserProfileModel> updateProfile(UserProfileModel profile);
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final Dio dio;

  UserRemoteDataSourceImpl({required this.dio});

  @override
  Future<AuthResult> register({
    required String email,
    required String password,
  }) async {
    try {
      final response = await dio.post(
        '/auth/register',
        data: {
          'email': email,
          'password': password,
        },
      );

      final user = UserModel.fromJson(response.data['user']);
      return AuthResult(
        user: user,
        token: response.data['token'] ?? '',
        refreshToken: response.data['refresh_token'] ?? '',
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await dio.post(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      final user = UserModel.fromJson(response.data['user']);
      return AuthResult(
        user: user,
        token: response.data['token'],
        refreshToken: response.data['refresh_token'],
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<AuthResult> refreshToken(String refreshToken) async {
    try {
      final response = await dio.post(
        '/auth/refresh',
        data: {
          'refresh_token': refreshToken,
        },
      );

      // For refresh, we don't get user data back, so we'll create a placeholder
      final user = UserModel(
        id: '',
        email: '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      return AuthResult(
        user: user,
        token: response.data['token'],
        refreshToken: response.data['refresh_token'],
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<UserModel> getUser(String userId) async {
    try {
      final response = await dio.get('/users/$userId');
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<UserProfileModel> createProfile(UserProfileModel profile) async {
    try {
      final response = await dio.post(
        '/users/${profile.userId}/profile',
        data: profile.toJson(),
      );
      return UserProfileModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<UserProfileModel> getProfile(String userId) async {
    try {
      final response = await dio.get('/users/$userId/profile');
      return UserProfileModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<UserProfileModel> updateProfile(UserProfileModel profile) async {
    try {
      final response = await dio.put(
        '/users/${profile.userId}/profile',
        data: profile.toJson(),
      );
      return UserProfileModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      if (data is Map<String, dynamic> && data.containsKey('error')) {
        return data['error'];
      }
    }
    return 'Network error occurred';
  }
}
