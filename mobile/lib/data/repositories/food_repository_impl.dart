import '../../domain/entities/food.dart';
import '../../domain/repositories/food_repository.dart';
import '../datasources/remote/food_remote_datasource.dart';

class FoodRepositoryImpl implements FoodRepository {
  final FoodRemoteDataSource remoteDataSource;

  FoodRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<FoodRecommendation>> getFoodRecommendations({
    required String userId,
    required String mealType,
    int count = 5,
  }) async {
    return await remoteDataSource.getFoodRecommendations(
      userId: userId,
      mealType: mealType,
      count: count,
    );
  }

  @override
  Future<List<Food>> searchFoods(String query) async {
    return await remoteDataSource.searchFoods(query);
  }

  @override
  Future<Food> getFood(String foodId) async {
    return await remoteDataSource
        .getFood(foodId);
  }

  @override
  Future<List<Food>> getAllFoods() async {
    return await remoteDataSource.getAllFoods();
  }
}
