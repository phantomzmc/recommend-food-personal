import '../repositories/food_repository.dart';

class SubmitFoodFeedback {
  final FoodRepository repository;

  SubmitFoodFeedback(this.repository);

  Future<void> call({
    required String userId,
    required String foodId,
    required int rating,
    String? comment,
    required String mealType,
  }) async {
    return await repository.submitFeedback(
      userId: userId,
      foodId: foodId,
      rating: rating,
      comment: comment,
      mealType: mealType,
    );
  }
}
