import 'package:flutter/material.dart';

import '../../domain/entities/food.dart';

class FoodRecommendationCard extends StatelessWidget {
  final FoodRecommendation recommendation;
  final VoidCallback onRate;
  final VoidCallback onViewDetails;

  const FoodRecommendationCard({
    super.key,
    required this.recommendation,
    required this.onRate,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final food = recommendation.food;
    if (food == null) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with food name and confidence
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    food.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getConfidenceColor(recommendation.confidence),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${recommendation.confidence}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Food category and cuisine
            Row(
              children: [
                Icon(Icons.category, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  food.category.toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (food.cuisine.isNotEmpty) ...[
                  const SizedBox(width: 16),
                  Icon(Icons.public, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    food.cuisine.first,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 12),

            // Nutritional info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNutritionItem(
                    'Calories',
                    '${food.nutritionalInfo.calories}',
                    Icons.local_fire_department,
                    Colors.orange,
                  ),
                  _buildNutritionItem(
                    'Protein',
                    '${food.nutritionalInfo.macronutrients.protein.toStringAsFixed(1)}g',
                    Icons.fitness_center,
                    Colors.red,
                  ),
                  _buildNutritionItem(
                    'Carbs',
                    '${food.nutritionalInfo.macronutrients.carbohydrates.toStringAsFixed(1)}g',
                    Icons.grain,
                    Colors.brown,
                  ),
                  _buildNutritionItem(
                    'Fat',
                    '${food.nutritionalInfo.macronutrients.fat.toStringAsFixed(1)}g',
                    Icons.opacity,
                    Colors.yellow[700]!,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Preparation info
            Row(
              children: [
                Icon(Icons.timer, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  '${food.preparationTime} min',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(width: 16),
                Icon(Icons.bar_chart, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  food.difficulty.toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Reasoning
            if (recommendation.reasoning.isNotEmpty) ...[
              Text(
                'Why we recommend this:',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
              ),
              const SizedBox(height: 4),
              ...recommendation.reasoning.take(2).map(
                    (reason) => Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '• ',
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              reason,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              const SizedBox(height: 12),
            ],

            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onViewDetails,
                    icon: const Icon(Icons.info_outline, size: 18),
                    label: const Text('Details'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onRate,
                    icon: const Icon(Icons.star_outline, size: 18),
                    label: const Text('Rate'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutritionItem(
      String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Color _getConfidenceColor(int confidence) {
    if (confidence >= 90) return Colors.green;
    if (confidence >= 80) return Colors.lightGreen;
    if (confidence >= 70) return Colors.orange;
    return Colors.red;
  }
}
