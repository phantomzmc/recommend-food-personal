import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/food.dart';
import '../bloc/food/food_bloc.dart';
import '../bloc/food/food_event.dart';
import '../bloc/food/food_state.dart';
import '../widgets/food_recommendation_card.dart';
import '../widgets/meal_type_selector.dart';
import '../widgets/rating_dialog.dart';

class MealRecommendationsPage extends StatefulWidget {
  const MealRecommendationsPage({super.key});

  @override
  State<MealRecommendationsPage> createState() =>
      _MealRecommendationsPageState();
}

class _MealRecommendationsPageState extends State<MealRecommendationsPage> {
  String selectedMealType = 'breakfast';
  final String userId = '550e8400-e29b-41d4-a716-446655440001'; // Demo user ID

  @override
  void initState() {
    super.initState();
    _loadRecommendations();
  }

  void _loadRecommendations() {
    context.read<FoodBloc>().add(GetFoodRecommendationsEvent(
          userId: userId,
          mealType: selectedMealType,
          count: 5,
        ));
  }

  void _onMealTypeChanged(String mealType) {
    setState(() {
      selectedMealType = mealType;
    });
    _loadRecommendations();
  }

  void _showRatingDialog(FoodRecommendation recommendation) {
    showDialog(
      context: context,
      builder: (context) => RatingDialog(
        foodName: recommendation.food?.name ?? 'Food Item',
        onRatingSubmitted: (rating, comment) {
          // Submit rating to backend
          context.read<FoodBloc>().add(SubmitFoodFeedbackEvent(
                userId: userId,
                foodId: recommendation.foodId,
                rating: rating,
                comment: comment.isNotEmpty ? comment : null,
                mealType: selectedMealType,
              ));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Recommendations'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          // Meal type selector
          Container(
            padding: const EdgeInsets.all(16),
            child: MealTypeSelector(
              selectedMealType: selectedMealType,
              onMealTypeChanged: _onMealTypeChanged,
            ),
          ),

          // Recommendations list
          Expanded(
            child: BlocListener<FoodBloc, FoodState>(
              listener: (context, state) {
                if (state is FoodFeedbackSubmitted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              child: BlocBuilder<FoodBloc, FoodState>(
                builder: (context, state) {
                  if (state is FoodLoading) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Finding perfect meals for you...'),
                        ],
                      ),
                    );
                  } else if (state is FoodRecommendationsLoaded) {
                    if (state.recommendations.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.restaurant_menu,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No recommendations available for ${state.mealType}',
                              style: Theme.of(context).textTheme.titleMedium,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Try updating your profile preferences',
                              style: Theme.of(context).textTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        _loadRecommendations();
                      },
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: state.recommendations.length,
                        itemBuilder: (context, index) {
                          final recommendation = state.recommendations[index];
                          return FoodRecommendationCard(
                            recommendation: recommendation,
                            onRate: () => _showRatingDialog(recommendation),
                            onViewDetails: () {
                              // TODO: Navigate to food details page
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Viewing details for ${recommendation.food?.name}'),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    );
                  } else if (state is FoodError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Colors.red[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Oops! Something went wrong',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            state.message,
                            style: Theme.of(context).textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _loadRecommendations,
                            child: const Text('Try Again'),
                          ),
                        ],
                      ),
                    );
                  }

                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.restaurant,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Welcome to Meal Recommendations!',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Select a meal type to get personalized suggestions',
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
