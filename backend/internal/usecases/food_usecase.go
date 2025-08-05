package usecases

import (
	"context"
	"fmt"

	"personalized-food-backend/internal/domain/entities"
	"personalized-food-backend/internal/domain/repositories"

	"github.com/google/uuid"
)

type FoodUseCase struct {
	foodRepo repositories.FoodRepository
	userRepo repositories.UserRepository
}

func NewFoodUseCase(foodRepo repositories.FoodRepository, userRepo repositories.UserRepository) *FoodUseCase {
	return &FoodUseCase{
		foodRepo: foodRepo,
		userRepo: userRepo,
	}
}

type CreateFoodRequest struct {
	Name            string                   `json:"name"`
	Category        string                   `json:"category"`
	Cuisine         []string                 `json:"cuisine"`
	NutritionalInfo entities.NutritionalInfo `json:"nutritional_info"`
	Allergens       []string                 `json:"allergens"`
	DietaryTags     []string                 `json:"dietary_tags"`
	PreparationTime int                      `json:"preparation_time"`
	Difficulty      string                   `json:"difficulty"`
}

type RecommendationRequest struct {
	UserID   uuid.UUID `json:"user_id"`
	MealType string    `json:"meal_type"`
	Count    int       `json:"count"`
}

type SubmitFeedbackRequest struct {
	UserID   uuid.UUID `json:"user_id"`
	FoodID   uuid.UUID `json:"food_id"`
	Rating   int       `json:"rating"`
	Comment  string    `json:"comment,omitempty"`
	MealType string    `json:"meal_type"`
}

func (uc *FoodUseCase) CreateFood(ctx context.Context, req CreateFoodRequest) (*entities.Food, error) {
	food := &entities.Food{
		ID:              uuid.New(),
		Name:            req.Name,
		Category:        req.Category,
		Cuisine:         req.Cuisine,
		NutritionalInfo: req.NutritionalInfo,
		Allergens:       req.Allergens,
		DietaryTags:     req.DietaryTags,
		PreparationTime: req.PreparationTime,
		Difficulty:      req.Difficulty,
	}

	if err := uc.foodRepo.Create(ctx, food); err != nil {
		return nil, err
	}

	return food, nil
}

func (uc *FoodUseCase) GetFood(ctx context.Context, foodID uuid.UUID) (*entities.Food, error) {
	return uc.foodRepo.GetByID(ctx, foodID)
}

func (uc *FoodUseCase) GetAllFoods(ctx context.Context) ([]entities.Food, error) {
	return uc.foodRepo.GetAll(ctx)
}

func (uc *FoodUseCase) SearchFoods(ctx context.Context, query string) ([]entities.Food, error) {
	return uc.foodRepo.Search(ctx, query)
}

func (uc *FoodUseCase) GetRecommendations(ctx context.Context, req RecommendationRequest) ([]entities.FoodRecommendation, error) {
	// Get user profile for personalization
	profile, err := uc.userRepo.GetProfile(ctx, req.UserID)
	if err != nil {
		// If no profile, return basic recommendations
		return uc.getBasicRecommendations(ctx, req.MealType, req.Count)
	}

	// Get foods by meal type category first
	var categoryFoods []entities.Food
	switch req.MealType {
	case "breakfast":
		categoryFoods, err = uc.foodRepo.GetByCategory(ctx, "breakfast")
	case "lunch":
		categoryFoods, err = uc.foodRepo.GetByCategory(ctx, "main")
		if err == nil {
			lunchFoods, _ := uc.foodRepo.GetByCategory(ctx, "lunch")
			categoryFoods = append(categoryFoods, lunchFoods...)
		}
	case "dinner":
		categoryFoods, err = uc.foodRepo.GetByCategory(ctx, "main")
	case "snack":
		categoryFoods, err = uc.foodRepo.GetByCategory(ctx, "snack")
	default:
		categoryFoods, err = uc.foodRepo.GetAll(ctx)
	}

	if err != nil {
		return nil, err
	}

	// Filter foods based on allergies and dietary preferences
	filteredFoods := uc.filterFoodsForUser(categoryFoods, profile)

	// Generate recommendations with enhanced scoring
	recommendations := make([]entities.FoodRecommendation, 0)
	count := req.Count
	if count > len(filteredFoods) {
		count = len(filteredFoods)
	}

	// Score and rank foods
	for i := 0; i < count && i < len(filteredFoods); i++ {
		food := filteredFoods[i]

		// Calculate scores based on user preferences
		confidence, nutritionalFit, preferenceFit, reasoning := uc.calculateFoodScore(food, profile, req.MealType)

		recommendation := entities.FoodRecommendation{
			FoodID:         food.ID,
			Food:           &food,
			Confidence:     confidence,
			NutritionalFit: nutritionalFit,
			PreferenceFit:  preferenceFit,
			Reasoning:      reasoning,
			MealType:       req.MealType,
		}
		recommendations = append(recommendations, recommendation)
	}

	return recommendations, nil
}

func (uc *FoodUseCase) getBasicRecommendations(ctx context.Context, mealType string, count int) ([]entities.FoodRecommendation, error) {
	// Get foods by meal type category
	var category string
	switch mealType {
	case "breakfast":
		category = "breakfast"
	case "lunch":
		category = "main"
	case "dinner":
		category = "main"
	case "snack":
		category = "snack"
	default:
		category = "main"
	}

	foods, err := uc.foodRepo.GetByCategory(ctx, category)
	if err != nil {
		return nil, err
	}

	recommendations := make([]entities.FoodRecommendation, 0)
	maxCount := count
	if maxCount > len(foods) {
		maxCount = len(foods)
	}

	for i := 0; i < maxCount; i++ {
		food := foods[i]
		recommendation := entities.FoodRecommendation{
			FoodID:         food.ID,
			Food:           &food,
			Confidence:     1,
			NutritionalFit: 1,
			PreferenceFit:  1,
			Reasoning:      []string{"Popular choice for " + mealType},
			MealType:       mealType,
		}
		recommendations = append(recommendations, recommendation)
	}

	return recommendations, nil
}

func (uc *FoodUseCase) filterFoodsForUser(foods []entities.Food, profile *entities.UserProfile) []entities.Food {
	filtered := make([]entities.Food, 0)

	for _, food := range foods {
		// Check for allergies
		hasAllergen := false
		for _, allergen := range profile.Allergies {
			for _, foodAllergen := range food.Allergens {
				if allergen == foodAllergen {
					hasAllergen = true
					break
				}
			}
			if hasAllergen {
				break
			}
		}

		if hasAllergen {
			continue
		}

		// Check dietary preferences - if user has preferences, food must match at least one
		if len(profile.DietaryPreferences) > 0 {
			matchesDiet := false
			for _, pref := range profile.DietaryPreferences {
				for _, tag := range food.DietaryTags {
					if pref == tag {
						matchesDiet = true
						break
					}
				}
				if matchesDiet {
					break
				}
			}
			if !matchesDiet {
				continue
			}
		}

		filtered = append(filtered, food)
	}

	return filtered
}

func (uc *FoodUseCase) calculateFoodScore(food entities.Food, profile *entities.UserProfile, mealType string) (int, int, int, []string) {
	reasoning := make([]string, 0)

	// Base scores
	confidence := 70
	nutritionalFit := 75
	preferenceFit := 80

	// Boost score for dietary preference matches
	dietMatches := 0
	for _, pref := range profile.DietaryPreferences {
		for _, tag := range food.DietaryTags {
			if pref == tag {
				dietMatches++
				preferenceFit += 5
				reasoning = append(reasoning, "Matches your "+pref+" preference")
			}
		}
	}

	// Boost score for cultural preference matches
	for _, culturalPref := range profile.CulturalPreferences {
		for _, cuisine := range food.Cuisine {
			if culturalPref == cuisine {
				preferenceFit += 8
				reasoning = append(reasoning, "Matches your "+culturalPref+" cuisine preference")
			}
		}
	}

	// Nutritional scoring based on meal type
	switch mealType {
	case "breakfast":
		if food.NutritionalInfo.Calories >= 200 && food.NutritionalInfo.Calories <= 400 {
			nutritionalFit += 10
			reasoning = append(reasoning, "Good calorie range for breakfast")
		}
		if food.NutritionalInfo.Macronutrients.Fiber >= 5 {
			nutritionalFit += 5
			reasoning = append(reasoning, "High fiber content for sustained energy")
		}
	case "lunch", "dinner":
		if food.NutritionalInfo.Calories >= 300 && food.NutritionalInfo.Calories <= 600 {
			nutritionalFit += 10
			reasoning = append(reasoning, "Appropriate calorie content for main meal")
		}
		if food.NutritionalInfo.Macronutrients.Protein >= 20 {
			nutritionalFit += 8
			reasoning = append(reasoning, "High protein content")
		}
	case "snack":
		if food.NutritionalInfo.Calories >= 100 && food.NutritionalInfo.Calories <= 250 {
			nutritionalFit += 10
			reasoning = append(reasoning, "Perfect snack portion size")
		}
	}

	// Health goal considerations
	for _, goal := range profile.HealthGoals {
		switch goal {
		case "weight-loss":
			if food.NutritionalInfo.Calories < 400 {
				nutritionalFit += 5
				reasoning = append(reasoning, "Lower calorie option supports weight loss")
			}
		case "muscle-gain":
			if food.NutritionalInfo.Macronutrients.Protein >= 20 {
				nutritionalFit += 8
				reasoning = append(reasoning, "High protein supports muscle building")
			}
		case "high-energy":
			if food.NutritionalInfo.Macronutrients.Carbohydrates >= 30 {
				nutritionalFit += 5
				reasoning = append(reasoning, "Good carbohydrate content for energy")
			}
		}
	}

	// Preparation time consideration
	if food.PreparationTime <= 15 {
		confidence += 5
		reasoning = append(reasoning, "Quick and easy to prepare")
	}

	// Ensure scores don't exceed 100
	if confidence > 100 {
		confidence = 100
	}
	if nutritionalFit > 100 {
		nutritionalFit = 100
	}
	if preferenceFit > 100 {
		preferenceFit = 100
	}

	// If no specific reasoning, add generic ones
	if len(reasoning) == 0 {
		reasoning = append(reasoning, "Nutritionally balanced option")
		reasoning = append(reasoning, "Suitable for "+mealType)
	}

	return confidence, nutritionalFit, preferenceFit, reasoning
}

func (uc *FoodUseCase) SubmitFeedback(ctx context.Context, req SubmitFeedbackRequest) (*entities.FoodFeedback, error) {
	// Validate rating
	if req.Rating < 1 || req.Rating > 5 {
		return nil, fmt.Errorf("rating must be between 1 and 5")
	}

	feedback := &entities.FoodFeedback{
		ID:       uuid.New(),
		UserID:   req.UserID,
		FoodID:   req.FoodID,
		Rating:   req.Rating,
		Comment:  req.Comment,
		MealType: req.MealType,
	}

	if err := uc.foodRepo.CreateFeedback(ctx, feedback); err != nil {
		return nil, err
	}

	return feedback, nil
}

func (uc *FoodUseCase) GetUserFeedback(ctx context.Context, userID uuid.UUID) ([]entities.FoodFeedback, error) {
	return uc.foodRepo.GetFeedbackByUser(ctx, userID)
}
