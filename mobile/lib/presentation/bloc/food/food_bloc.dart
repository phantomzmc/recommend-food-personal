import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personalized_food_mobile/domain/usecases/get_all_food_recommendations.dart';

import '../../../domain/usecases/get_food_recommendations.dart';
import '../../../domain/usecases/search_foods.dart';
import '../../../domain/usecases/submit_food_feedback.dart';
import 'food_event.dart';
import 'food_state.dart';

class FoodBloc extends Bloc<FoodEvent, FoodState> {
  final GetFoodRecommendations getFoodRecommendations;
  final GetAllFoodRecommendations getAllFoodRecommendations;
  final SearchFoods searchFoods;
  final SubmitFoodFeedback submitFoodFeedback;

  FoodBloc({
    required this.getFoodRecommendations,
    required this.getAllFoodRecommendations,
    required this.searchFoods,
    required this.submitFoodFeedback,
  }) : super(FoodInitial()) {
    on<GetFoodRecommendationsEvent>(_onGetFoodRecommendations);
    on<GetAllFoodRecommendationsEvent>(_onGetAllFoodRecommendations);
    on<SearchFoodsEvent>(_onSearchFoods);
    on<SubmitFoodFeedbackEvent>(_onSubmitFoodFeedback);
  }

  Future<void> _onGetFoodRecommendations(
    GetFoodRecommendationsEvent event,
    Emitter<FoodState> emit,
  ) async {
    emit(FoodLoading());
    try {
      final recommendations = await getFoodRecommendations(
        userId: event.userId,
        mealType: event.mealType,
        count: event.count,
      );
      emit(FoodRecommendationsLoaded(
        recommendations: recommendations,
        mealType: event.mealType,
      ));
    } catch (e) {
      emit(FoodError(message: e.toString()));
    }
  }

  Future<void> _onGetAllFoodRecommendations(
    GetAllFoodRecommendationsEvent event,
    Emitter<FoodState> emit,
  ) async {
    emit(FoodLoading());
    try {
      final allRecommendations = await getAllFoodRecommendations();
      emit(FoodAllRecommendationsLoaded(
        allRecommendations: allRecommendations,
      ));
    } catch (e) {
      emit(FoodError(message: e.toString()));
    }
  }

  Future<void> _onSearchFoods(
    SearchFoodsEvent event,
    Emitter<FoodState> emit,
  ) async {
    emit(FoodLoading());
    try {
      final foods = await searchFoods(event.query);
      emit(FoodSearchResults(foods: foods, query: event.query));
    } catch (e) {
      emit(FoodError(message: e.toString()));
    }
  }

  Future<void> _onSubmitFoodFeedback(
    SubmitFoodFeedbackEvent event,
    Emitter<FoodState> emit,
  ) async {
    try {
      await submitFoodFeedback(
        userId: event.userId,
        foodId: event.foodId,
        rating: event.rating,
        comment: event.comment,
        mealType: event.mealType,
      );
      emit(
          const FoodFeedbackSubmitted(message: 'Thank you for your feedback!'));
    } catch (e) {
      emit(FoodError(message: e.toString()));
    }
  }
}
