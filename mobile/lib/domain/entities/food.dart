import 'package:equatable/equatable.dart';

class Food extends Equatable {
  final String id;
  final String name;
  final String category;
  final List<String> cuisine;
  final NutritionalInfo nutritionalInfo;
  final List<String> allergens;
  final List<String> dietaryTags;
  final int preparationTime;
  final String difficulty;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Food({
    required this.id,
    required this.name,
    required this.category,
    required this.cuisine,
    required this.nutritionalInfo,
    required this.allergens,
    required this.dietaryTags,
    required this.preparationTime,
    required this.difficulty,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object> get props => [
        id,
        name,
        category,
        cuisine,
        nutritionalInfo,
        allergens,
        dietaryTags,
        preparationTime,
        difficulty,
        createdAt,
        updatedAt,
      ];
}

class NutritionalInfo extends Equatable {
  final int calories;
  final Macronutrients macronutrients;
  final Map<String, int> micronutrients;
  final String servingSize;

  const NutritionalInfo({
    required this.calories,
    required this.macronutrients,
    required this.micronutrients,
    required this.servingSize,
  });

  @override
  List<Object> get props =>
      [calories, macronutrients, micronutrients, servingSize];
}

class Macronutrients extends Equatable {
  final int protein;
  final int carbohydrates;
  final int fat;
  final int fiber;

  const Macronutrients({
    required this.protein,
    required this.carbohydrates,
    required this.fat,
    required this.fiber,
  });

  @override
  List<Object> get props => [protein, carbohydrates, fat, fiber];
}

class FoodRecommendation extends Equatable {
  final String foodId;
  final Food? food;
  final int confidence;
  final int nutritionalFit;
  final int preferenceFit;
  final List<String> reasoning;
  final String mealType;

  const FoodRecommendation({
    required this.foodId,
    this.food,
    required this.confidence,
    required this.nutritionalFit,
    required this.preferenceFit,
    required this.reasoning,
    required this.mealType,
  });

  @override
  List<Object?> get props => [
        foodId,
        food,
        confidence,
        nutritionalFit,
        preferenceFit,
        reasoning,
        mealType,
      ];
}
