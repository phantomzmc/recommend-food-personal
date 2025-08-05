import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/local/auth_local_datasource.dart';
import '../../data/datasources/remote/api_client.dart';
import '../../data/datasources/remote/food_remote_datasource.dart';
import '../../data/datasources/remote/user_remote_datasource.dart';
import '../../data/repositories/food_repository_impl.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../../domain/repositories/food_repository.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/usecases/create_profile.dart';
import '../../domain/usecases/create_user.dart';
import '../../domain/usecases/get_all_food_recommendations.dart';
import '../../domain/usecases/get_profile.dart';
import '../../domain/usecases/login_user.dart';
import '../../domain/usecases/get_food_recommendations.dart';
import '../../domain/usecases/search_foods.dart';
import '../../domain/usecases/submit_food_feedback.dart';
import '../../presentation/bloc/food/food_bloc.dart';
import '../../presentation/bloc/user/user_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> initializeDependencies() async {
  // External dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  const secureStorage = FlutterSecureStorage();
  sl.registerLazySingleton(() => secureStorage);

  final dio = Dio(
    BaseOptions(
      baseUrl: 'http://localhost:8080/api/v1',
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 3),
    ),
  );

  // Dio Base API
  sl.registerLazySingleton(() => dio);

  // Local Data sources
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(
      secureStorage: sl(),
      sharedPreferences: sl(),
    ),
  );

  // Core
  sl.registerLazySingleton(() => ApiClient(sl(), sl()));

  // Remote Data sources
  sl.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<FoodRemoteDataSource>(
    () => FoodRemoteDataSourceImpl(sl<ApiClient>()),
  );

  // Repositories
  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );
  sl.registerLazySingleton<FoodRepository>(
    () => FoodRepositoryImpl(sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => CreateUser(sl()));
  sl.registerLazySingleton(() => LoginUser(sl()));
  sl.registerLazySingleton(() => CreateProfile(sl()));
  sl.registerLazySingleton(() => GetProfile(sl()));
  sl.registerLazySingleton(() => GetFoodRecommendations(sl()));
  sl.registerLazySingleton(() => GetAllFoodRecommendations(sl()));
  sl.registerLazySingleton(() => SearchFoods(sl()));
  sl.registerLazySingleton(() => SubmitFoodFeedback(sl()));

  // Blocs
  sl.registerFactory(
    () => UserBloc(
      createUser: sl(),
      loginUser: sl(),
      getProfile: sl(),
      createProfile: sl(),
      userRepository: sl(),
    ),
  );
  sl.registerFactory(
    () => FoodBloc(
      getFoodRecommendations: sl(),
      getAllFoodRecommendations: sl(),
      searchFoods: sl(),
      submitFoodFeedback: sl(),
    ),
  );
}
