import '../../models/food_model.dart';
import 'api_client.dart';

abstract class FoodRemoteDataSource {
  Future<List<FoodRecommendationModel>> getFoodRecommendations({
    required String userId,
    required String mealType,
    int count = 5,
  });
  Future<List<FoodModel>> searchFoods(String query);
  Future<FoodModel> getFood(String foodId);
  Future<List<FoodModel>> getAllFoods();

  Future<void> submitFeedback({
    required String userId,
    required String foodId,
    required int rating,
    String? comment,
    required String mealType,
  });
}

class FoodRemoteDataSourceImpl implements FoodRemoteDataSource {
  final ApiClient apiClient;

  FoodRemoteDataSourceImpl(this.apiClient);

  @override
  Future<List<FoodRecommendationModel>> getFoodRecommendations({
    required String userId,
    required String mealType,
    int count = 5,
  }) async {
    final response =
        await apiClient.get('/foods/recommendations', queryParameters: {
      'user_id': userId,
      'meal_type': mealType,
      'count': count.toString(),
    });

    final List<dynamic> recommendationsJson = response.data['recommendations'];
    return recommendationsJson
        .map((json) => FoodRecommendationModel.fromJson(json))
        .toList();
  }

  @override
  Future<List<FoodModel>> searchFoods(String query) async {
    final response = await apiClient.get('/foods/search', queryParameters: {
      'q': query,
    });

    final List<dynamic> foodsJson = response.data['foods'];
    return foodsJson.map((json) => FoodModel.fromJson(json)).toList();
  }

  @override
  Future<FoodModel> getFood(String foodId) async {
    final response = await apiClient.get('/foods/$foodId');
    return FoodModel.fromJson(response.data);
  }

  @override
  Future<List<FoodModel>> getAllFoods() async {
    final response = await apiClient.get('/foods');
    final List<dynamic> foodsJson = response.data['foods'];
    return foodsJson.map((json) => FoodModel.fromJson(json)).toList();
  }

  @override
  Future<void> submitFeedback({
    required String userId,
    required String foodId,
    required int rating,
    String? comment,
    required String mealType,
  }) async {
    await apiClient.post('/foods/feedback', data: {
      'user_id': userId,
      'food_id': foodId,
      'rating': rating,
      'comment': comment ?? '',
      'meal_type': mealType,
    });
  }
}
