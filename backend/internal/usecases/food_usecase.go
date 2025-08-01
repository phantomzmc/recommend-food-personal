package usecases

import (
	"context"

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

	// Get all foods and filter based on user preferences
	allFoods, err := uc.foodRepo.GetAll(ctx)
	if err != nil {
		return nil, err
	}

	// Filter foods based on allergies and dietary preferences
	filteredFoods := uc.filterFoodsForUser(allFoods, profile)

	// Generate recommendations with basic scoring
	recommendations := make([]entities.FoodRecommendation, 0)
	count := req.Count
	if count > len(filteredFoods) {
		count = len(filteredFoods)
	}

	// Simple random selection for MVP
	for i := 0; i < count && i < len(filteredFoods); i++ {
		food := filteredFoods[i]
		recommendation := entities.FoodRecommendation{
			FoodID:         food.ID,
			Food:           &food,
			// Confidence:     0.7 + rand.Float64()*0.3, // Random confidence between 0.7-1.0
			// NutritionalFit: 0.8,
			// PreferenceFit:  0.9,
			Confidence:     1, // Random confidence between 0.7-1.0
			NutritionalFit: 1,
			PreferenceFit:  1,
			Reasoning:      []string{"Matches your dietary preferences", "Good nutritional balance"},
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

		// Check dietary preferences
		matchesDiet := len(profile.DietaryPreferences) == 0 // If no preferences, include all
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

		if matchesDiet {
			filtered = append(filtered, food)
		}
	}

	return filtered
}
