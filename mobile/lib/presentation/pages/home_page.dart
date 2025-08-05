import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/food/food_bloc.dart';
import '../bloc/food/food_event.dart';
import '../bloc/food/food_state.dart';
import 'meal_recommendations_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    // Load sample recommendations for demo
    // context.read<FoodBloc>().add(const GetFoodRecommendationsEvent(
    //       userId: '43f0173d-e7b8-4b8d-ba5e-7ac48845539d',
    //       mealType: 'breakfast',
    //     ));
    context.read<FoodBloc>().add(GetAllFoodRecommendationsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Personalized Food'),
      ),
      body: BlocBuilder<FoodBloc, FoodState>(
        builder: (context, state) {
          if (state is FoodLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is FoodRecommendationsLoaded) {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.recommendations.length,
              itemBuilder: (context, index) {
                final recommendation = state.recommendations[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recommendation.food?.name ?? 'Food Item',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Confidence: ${(recommendation.confidence * 100).toStringAsFixed(1)}%',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        if (recommendation.reasoning.isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Why this recommendation:',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              ...recommendation.reasoning.map(
                                (reason) => Text(
                                  '• $reason',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          } else if (state is FoodError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Error: ${state.message}',
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      // context
                      //     .read<FoodBloc>()
                      //     .add(const GetFoodRecommendationsEvent(
                      //       userId: '43f0173d-e7b8-4b8d-ba5e-7ac48845539d',
                      //       mealType: 'breakfast',
                      //     ));
                      context
                          .read<FoodBloc>()
                          .add(GetAllFoodRecommendationsEvent());
                    },
                    child: const Text('Retry'),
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
                  Icons.restaurant_menu,
                  size: 80,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 24),
                Text(
                  'Welcome to Personalized Food!',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'Get personalized meal recommendations\nbased on your preferences',
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const MealRecommendationsPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.restaurant),
                  label: const Text('Get Meal Recommendations'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const MealRecommendationsPage(),
            ),
          );
        },
        tooltip: 'Get Recommendations',
        child: const Icon(Icons.restaurant),
      ),
    );
  }
}
