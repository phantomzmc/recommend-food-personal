package main

import (
	"encoding/json"
	"log"

	"personalized-food-backend/internal/infrastructure/database"
	"personalized-food-backend/internal/infrastructure/database/models"

	"github.com/google/uuid"
)

func main() {
	// Connect to database
	database.Connect()
	database.Migrate()

	// Seed sample data
	// seedUsers()
	// seedUserProfiles()
	seedFoods()

	log.Println("Database seeded successfully!")
}

func seedUsers() {
	users := []models.User{
		{
			ID:       uuid.MustParse("550e8400-e29b-41d4-a716-446655440001"),
			Email:    "john@example.com",
			PasswordHash: "$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi", // password
		},
		{
			ID:       uuid.MustParse("550e8400-e29b-41d4-a716-446655440002"),
			Email:    "sarah@example.com",
			PasswordHash: "$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi", // password
		},
	}

	for _, user := range users {
		if err := database.DB.Create(&user).Error; err != nil {
			log.Printf("Error seeding user %s: %v", user.Email, err)
		} else {
			log.Printf("Seeded user: %s", user.Email)
		}
	}
}

func seedUserProfiles() {
	profiles := []models.UserProfile{
		{
			UserID:       uuid.MustParse("550e8400-e29b-41d4-a716-446655440001"),
			Age:          28,
			Gender:       "male",
			Height:       175,
			Weight:       70,
			ActivityLevel: "moderate",
			DietaryPreferences: []string{"balanced", "high-protein"},
			Allergies:    []string{},
			CulturalPreferences: []string{"Mediterranean", "American"},
			HealthGoals:  []string{"muscle-gain", "maintain-weight"},
		},
		{
			UserID:       uuid.MustParse("550e8400-e29b-41d4-a716-446655440002"),
			Age:          32,
			Gender:       "female",
			Height:       165,
			Weight:       60,
			ActivityLevel: "high",
			DietaryPreferences: []string{"vegetarian", "low-carb"},
			Allergies:    []string{"dairy"},
			CulturalPreferences: []string{"Asian", "Mediterranean"},
			HealthGoals:  []string{"weight-loss", "increase-energy"},
		},
	}

	for _, profile := range profiles {
		if err := database.DB.Create(&profile).Error; err != nil {
			log.Printf("Error seeding profile for user %s: %v", profile.UserID, err)
		} else {
			log.Printf("Seeded profile for user: %s", profile.UserID)
		}
	}
}

func seedFoods() {
	foods := []models.Food{
		{
			ID:       uuid.New(),
			Name:     "Oatmeal with Berries",
			Category: "breakfast",
			Cuisine:  []string{"American", "Healthy"},
			NutritionalInfo: createNutritionalInfo(map[string]interface{}{
				"calories": 250,
				"macronutrients": map[string]interface{}{
					"protein":       8,
					"carbohydrates": 45,
					"fat":           4,
					"fiber":         8,
				},
				"micronutrients": map[string]interface{}{
					"vitamin_c": 15,
					"iron":      2,
				},
				"serving_size": "1 bowl",
			}),
			Allergens:       []string{},
			DietaryTags:     []string{"vegetarian", "vegan", "gluten-free"},
			PreparationTime: 10,
			DifficultyLevel: "easy",
		},
		{
			ID:       uuid.New(),
			Name:     "Grilled Chicken Salad",
			Category: "main",
			Cuisine:  []string{"Mediterranean", "Healthy"},
			NutritionalInfo: createNutritionalInfo(map[string]interface{}{
				"calories": 350,
				"macronutrients": map[string]interface{}{
					"protein":       35,
					"carbohydrates": 15,
					"fat":           18,
					"fiber":         5,
				},
				"micronutrients": map[string]interface{}{
					"vitamin_a": 120,
					"vitamin_c": 25,
					"iron":      3,
				},
				"serving_size": "1 large salad",
			}),
			Allergens:       []string{},
			DietaryTags:     []string{"high-protein", "low-carb", "gluten-free"},
			PreparationTime: 20,
			DifficultyLevel: "medium",
		},
		{
			ID:       uuid.New(),
			Name:     "Quinoa Buddha Bowl",
			Category: "main",
			Cuisine:  []string{"Healthy", "International"},
			NutritionalInfo: createNutritionalInfo(map[string]interface{}{
				"calories": 420,
				"macronutrients": map[string]interface{}{
					"protein":       16,
					"carbohydrates": 65,
					"fat":           12,
					"fiber":         10,
				},
				"micronutrients": map[string]interface{}{
					"vitamin_k": 85,
					"folate":    45,
					"magnesium": 120,
				},
				"serving_size": "1 bowl",
			}),
			Allergens:       []string{},
			DietaryTags:     []string{"vegetarian", "vegan", "gluten-free", "high-fiber"},
			PreparationTime: 25,
			DifficultyLevel: "medium",
		},
		{
			ID:       uuid.New(),
			Name:     "Greek Yogurt with Nuts",
			Category: "snack",
			Cuisine:  []string{"Greek", "Healthy"},
			NutritionalInfo: createNutritionalInfo(map[string]interface{}{
				"calories": 180,
				"macronutrients": map[string]interface{}{
					"protein":       15,
					"carbohydrates": 12,
					"fat":           8,
					"fiber":         2,
				},
				"micronutrients": map[string]interface{}{
					"calcium":   200,
					"vitamin_b": 12,
				},
				"serving_size": "1 cup",
			}),
			Allergens:       []string{"dairy", "nuts"},
			DietaryTags:     []string{"vegetarian", "high-protein", "probiotic"},
			PreparationTime: 5,
			DifficultyLevel: "easy",
		},
		{
			ID:       uuid.New(),
			Name:     "Salmon with Sweet Potato",
			Category: "main",
			Cuisine:  []string{"American", "Healthy"},
			NutritionalInfo: createNutritionalInfo(map[string]interface{}{
				"calories": 450,
				"macronutrients": map[string]interface{}{
					"protein":       40,
					"carbohydrates": 35,
					"fat":           18,
					"fiber":         6,
				},
				"micronutrients": map[string]interface{}{
					"omega_3":   2,
					"vitamin_d": 15,
					"vitamin_a": 180,
				},
				"serving_size": "1 fillet with 1 medium sweet potato",
			}),
			Allergens:       []string{"fish"},
			DietaryTags:     []string{"high-protein", "omega-3", "gluten-free"},
			PreparationTime: 30,
			DifficultyLevel: "medium",
		},
		{
			ID:       uuid.New(),
			Name:     "Tofu Stir Fry",
			Category: "main",
			Cuisine:  []string{"Asian", "Chinese"},
			NutritionalInfo: createNutritionalInfo(map[string]interface{}{
				"calories": 320,
				"macronutrients": map[string]interface{}{
					"protein":       18,
					"carbohydrates": 25,
					"fat":           15,
					"fiber":         8,
				},
				"serving_size": "1 bowl",
			}),
			Allergens:       []string{"soy"},
			DietaryTags:     []string{"vegetarian", "vegan", "low-carb"},
			PreparationTime: 15,
			DifficultyLevel: "easy",
		},
		{
			ID:       uuid.New(),
			Name:     "Avocado Toast",
			Category: "breakfast",
			Cuisine:  []string{"Modern", "Healthy"},
			NutritionalInfo: createNutritionalInfo(map[string]interface{}{
				"calories": 280,
				"macronutrients": map[string]interface{}{
					"protein":       8,
					"carbohydrates": 30,
					"fat":           18,
					"fiber":         12,
				},
				"serving_size": "2 slices",
			}),
			Allergens:       []string{"gluten"},
			DietaryTags:     []string{"vegetarian", "vegan", "high-fiber"},
			PreparationTime: 8,
			DifficultyLevel: "easy",
		},
		{
			ID:       uuid.New(),
			Name:     "Protein Smoothie",
			Category: "snack",
			Cuisine:  []string{"Healthy", "Modern"},
			NutritionalInfo: createNutritionalInfo(map[string]interface{}{
				"calories": 220,
				"macronutrients": map[string]interface{}{
					"protein":       25,
					"carbohydrates": 15,
					"fat":           6,
					"fiber":         4,
				},
				"serving_size": "1 large glass",
			}),
			Allergens:       []string{},
			DietaryTags:     []string{"high-protein", "low-carb", "gluten-free"},
			PreparationTime: 5,
			DifficultyLevel: "easy",
		},
		{
			ID:       uuid.New(),
			Name:     "Mediterranean Wrap",
			Category: "lunch",
			Cuisine:  []string{"Mediterranean", "Healthy"},
			NutritionalInfo: createNutritionalInfo(map[string]interface{}{
				"calories": 380,
				"macronutrients": map[string]interface{}{
					"protein":       20,
					"carbohydrates": 45,
					"fat":           14,
					"fiber":         6,
				},
				"serving_size": "1 wrap",
			}),
			Allergens:       []string{"gluten"},
			DietaryTags:     []string{"vegetarian", "balanced"},
			PreparationTime: 12,
			DifficultyLevel: "easy",
		},
	}

	for _, food := range foods {
		if err := database.DB.Create(&food).Error; err != nil {
			log.Printf("Error seeding food %s: %v", food.Name, err)
		} else {
			log.Printf("Seeded food: %s", food.Name)
		}
	}
}

func createNutritionalInfo(data map[string]interface{}) []byte {
	jsonData, err := json.Marshal(data)
	if err != nil {
		log.Printf("Error marshaling nutritional info: %v", err)
		return []byte("{}")
	}
	return jsonData
}
