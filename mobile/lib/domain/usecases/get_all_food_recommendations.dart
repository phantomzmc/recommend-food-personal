import '../entities/food.dart';
import '../repositories/food_repository.dart';

class GetAllFoodRecommendations {
  final FoodRepository repository;

  GetAllFoodRecommendations(this.repository);

  Future<List<Food>> call() async {
    return await repository.getAllFoods();
  }
}
