import 'package:equatable/equatable.dart';
import '../../../domain/entities/food.dart';

abstract class FoodState extends Equatable {
  const FoodState();

  @override
  List<Object> get props => [];
}

class FoodInitial extends FoodState {}

class FoodLoading extends FoodState {}

class FoodRecommendationsLoaded extends FoodState {
  final List<FoodRecommendation> recommendations;
  final String mealType;

  const FoodRecommendationsLoaded({
    required this.recommendations,
    required this.mealType,
  });

  @override
  List<Object> get props => [recommendations, mealType];
}

class FoodAllRecommendationsLoaded extends FoodState {
  final List<Food> allRecommendations;

  const FoodAllRecommendationsLoaded({
    required this.allRecommendations,
  });

  @override
  List<Object> get props => [allRecommendations];
}

class FoodSearchResults extends FoodState {
  final List<Food> foods;
  final String query;

  const FoodSearchResults({
    required this.foods,
    required this.query,
  });

  @override
  List<Object> get props => [foods, query];
}

class FoodError extends FoodState {
  final String message;

  const FoodError({required this.message});

  @override
  List<Object> get props => [message];
}

class FoodFeedbackSubmitted extends FoodState {
  final String message;

  const FoodFeedbackSubmitted({required this.message});

  @override
  List<Object> get props => [message];
}
