import '../../domain/entities/food.dart';

class FoodModel extends Food {
  const FoodModel({
    required super.id,
    required super.name,
    required super.category,
    required super.cuisine,
    required super.nutritionalInfo,
    required super.allergens,
    required super.dietaryTags,
    required super.preparationTime,
    required super.difficulty,
    required super.createdAt,
    required super.updatedAt,
  });

  factory FoodModel.fromJson(Map<String, dynamic> json) {
    return FoodModel(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      cuisine: List<String>.from(json['cuisine'] ?? []),
      nutritionalInfo: NutritionalInfoModel.fromJson(json['nutritional_info']),
      allergens: List<String>.from(json['allergens'] ?? []),
      dietaryTags: List<String>.from(json['dietary_tags'] ?? []),
      preparationTime: json['preparation_time'],
      difficulty: json['difficulty'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'cuisine': cuisine,
      'nutritional_info': (nutritionalInfo as NutritionalInfoModel).toJson(),
      'allergens': allergens,
      'dietary_tags': dietaryTags,
      'preparation_time': preparationTime,
      'difficulty': difficulty,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class NutritionalInfoModel extends NutritionalInfo {
  const NutritionalInfoModel({
    required super.calories,
    required super.macronutrients,
    required super.micronutrients,
    required super.servingSize,
  });

  factory NutritionalInfoModel.fromJson(Map<String, dynamic> json) {
    return NutritionalInfoModel(
      calories: json['calories'],
      macronutrients: MacronutrientsModel.fromJson(json['macronutrients']),
      micronutrients: Map<String, int>.from(json['micronutrients'] ?? {}),
      servingSize: json['serving_size'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'calories': calories,
      'macronutrients': (macronutrients as MacronutrientsModel).toJson(),
      'micronutrients': micronutrients,
      'serving_size': servingSize,
    };
  }
}

class MacronutrientsModel extends Macronutrients {
  const MacronutrientsModel({
    required super.protein,
    required super.carbohydrates,
    required super.fat,
    required super.fiber,
  });

  factory MacronutrientsModel.fromJson(Map<String, dynamic> json) {
    return MacronutrientsModel(
      protein: json['protein'],
      carbohydrates: json['carbohydrates'],
      fat: json['fat'],
      fiber: json['fiber'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'protein': protein,
      'carbohydrates': carbohydrates,
      'fat': fat,
      'fiber': fiber,
    };
  }
}

class FoodRecommendationModel extends FoodRecommendation {
  const FoodRecommendationModel({
    required super.foodId,
    super.food,
    required super.confidence,
    required super.nutritionalFit,
    required super.preferenceFit,
    required super.reasoning,
    required super.mealType,
  });

  factory FoodRecommendationModel.fromJson(Map<String, dynamic> json) {
    return FoodRecommendationModel(
      foodId: json['food_id'],
      food: json['food'] != null ? FoodModel.fromJson(json['food']) : null,
      confidence: json['confidence'],
      nutritionalFit: json['nutritional_fit'],
      preferenceFit: json['preference_fit'],
      reasoning: List<String>.from(json['reasoning'] ?? []),
      mealType: json['meal_type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'food_id': foodId,
      'food': food != null ? (food as FoodModel).toJson() : null,
      'confidence': confidence,
      'nutritional_fit': nutritionalFit,
      'preference_fit': preferenceFit,
      'reasoning': reasoning,
      'meal_type': mealType,
    };
  }
}
