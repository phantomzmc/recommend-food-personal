import 'package:equatable/equatable.dart';

abstract class FoodEvent extends Equatable {
  const FoodEvent();

  @override
  List<Object> get props => [];
}

class GetFoodRecommendationsEvent extends FoodEvent {
  final String userId;
  final String mealType;
  final int count;

  const GetFoodRecommendationsEvent({
    required this.userId,
    required this.mealType,
    this.count = 5,
  });

  @override
  List<Object> get props => [userId, mealType, count];
}

class GetAllFoodRecommendationsEvent extends FoodEvent {
  @override
  List<Object> get props => [];
}

class SearchFoodsEvent extends FoodEvent {
  final String query;

  const SearchFoodsEvent({required this.query});

  @override
  List<Object> get props => [query];
}

class SubmitFoodFeedbackEvent extends FoodEvent {
  final String userId;
  final String foodId;
  final int rating;
  final String? comment;
  final String mealType;

  const SubmitFoodFeedbackEvent({
    required this.userId,
    required this.foodId,
    required this.rating,
    this.comment,
    required this.mealType,
  });

  @override
  List<Object> get props => [userId, foodId, rating, mealType];
}
