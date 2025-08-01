import '../entities/food.dart';
import '../repositories/food_repository.dart';

class GetFoodRecommendations {
  final FoodRepository repository;

  GetFoodRecommendations(this.repository);

  Future<List<FoodRecommendation>> call({
    required String userId,
    required String mealType,
    int count = 5,
  }) async {
    return await repository.getFoodRecommendations(
      userId: userId,
      mealType: mealType,
      count: count,
    );
  }
}
