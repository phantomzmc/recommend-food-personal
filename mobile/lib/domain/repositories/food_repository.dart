import '../entities/food.dart';

abstract class FoodRepository {
  Future<List<FoodRecommendation>> getFoodRecommendations({
    required String userId,
    required String mealType,
    int count = 5,
  });
  Future<List<Food>> searchFoods(String query);
  Future<Food> getFood(String foodId);
  Future<List<Food>> getAllFoods();

  Future<void> submitFeedback({
    required String userId,
    required String foodId,
    required int rating,
    String? comment,
    required String mealType,
  });
}
