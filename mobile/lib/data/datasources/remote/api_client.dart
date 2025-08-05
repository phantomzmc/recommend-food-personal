import 'package:dio/dio.dart';
import '../local/auth_local_datasource.dart';

class ApiClient {
  final Dio _dio;
  final AuthLocalDataSource _authLocalDataSource;

  ApiClient(this._dio, this._authLocalDataSource) {
    _dio.interceptors.add(AuthInterceptor(_authLocalDataSource));
  }

  Future<Response> get(String path,
      {Map<String, dynamic>? queryParameters}) async {
    try {
      final response = await _dio.get(path, queryParameters: queryParameters);
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> post(String path, {dynamic data}) async {
    try {
      final response = await _dio.post(path, data: data);
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> put(String path, {dynamic data}) async {
    try {
      final response = await _dio.put(path, data: data);
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> delete(String path) async {
    try {
      final response = await _dio.delete(path);
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception('Connection timeout');
      case DioExceptionType.badResponse:
        return Exception('Server error: ${error.response?.data}');
      case DioExceptionType.cancel:
        return Exception('Request cancelled');
      default:
        return Exception('Network error');
    }
  }
}

class AuthInterceptor extends Interceptor {
  final AuthLocalDataSource _authLocalDataSource;

  AuthInterceptor(this._authLocalDataSource);

  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    // Skip auth for login/register endpoints
    if (options.path.contains('/auth/')) {
      return handler.next(options);
    }

    final token = await _authLocalDataSource.getToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // Token expired, try to refresh
      try {
        final refreshToken = await _authLocalDataSource.getRefreshToken();
        if (refreshToken != null) {
          // Create a new Dio instance to avoid interceptor loops
          final dio = Dio();
          dio.options.baseUrl = err.requestOptions.baseUrl;

          final response = await dio.post('/api/v1/auth/refresh', data: {
            'refresh_token': refreshToken,
          });

          if (response.statusCode == 200) {
            final newToken = response.data['token'];
            final newRefreshToken = response.data['refresh_token'];

            await _authLocalDataSource.saveTokens(
              token: newToken,
              refreshToken: newRefreshToken,
            );

            // Retry the original request with new token
            final requestOptions = err.requestOptions;
            requestOptions.headers['Authorization'] = 'Bearer $newToken';

            final retryResponse = await Dio().fetch(requestOptions);
            return handler.resolve(retryResponse);
          }
        }
      } catch (e) {
        // Refresh failed, clear tokens
        await _authLocalDataSource.clearTokens();
      }
    }

    handler.next(err);
  }
}
