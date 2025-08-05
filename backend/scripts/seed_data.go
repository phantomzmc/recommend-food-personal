package main

import (
	"encoding/json"
	"log"

	"personalized-food-backend/internal/infrastructure/database"
	"personalized-food-backend/internal/infrastructure/database/models"

	"github.com/google/uuid"
	"golang.org/x/crypto/bcrypt"
)

func main() {
	// Connect to database
	database.Connect()
	database.Migrate()

	_seedFoods()
	_seedUsers()
	_seedUserProfiles()
	_seedTestUser()
	
	log.Println("Database seeded successfully!")
}

func _seedUsers() {
	users := []models.User{
		{
			ID:           uuid.MustParse("550e8400-e29b-41d4-a716-446655440001"),
			Email:        "john@example.com",
			PasswordHash: "$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi", // password
		},
		{
			ID:           uuid.MustParse("550e8400-e29b-41d4-a716-446655440002"),
			Email:        "sarah@example.com",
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

func _seedUserProfiles() {
	profiles := []models.UserProfile{
		{
			UserID:              uuid.MustParse("550e8400-e29b-41d4-a716-446655440001"),
			Age:                 28,
			Gender:              "male",
			Height:              175,
			Weight:              70,
			ActivityLevel:       "moderate",
			DietaryPreferences:  []string{"balanced", "high-protein"},
			Allergies:           []string{},
			CulturalPreferences: []string{"Mediterranean", "American"},
			HealthGoals:         []string{"muscle-gain", "maintain-weight"},
		},
		{
			UserID:              uuid.MustParse("550e8400-e29b-41d4-a716-446655440002"),
			Age:                 32,
			Gender:              "female",
			Height:              165,
			Weight:              60,
			ActivityLevel:       "high",
			DietaryPreferences:  []string{"vegetarian", "low-carb"},
			Allergies:           []string{"dairy"},
			CulturalPreferences: []string{"Asian", "Mediterranean"},
			HealthGoals:         []string{"weight-loss", "increase-energy"},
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

func _seedFoods() {
	foods := []models.Food{
		{
			ID:       uuid.New(),
			Name:     "Oatmeal with Berries",
			Category: "breakfast",
			Cuisine:  []string{"American", "Healthy"},
			NutritionalInfo: _createNutritionalInfo(map[string]any{
				"calories": 250,
				"macronutrients": map[string]any{
					"protein":       8.0,
					"carbohydrates": 45.0,
					"fat":           4.0,
					"fiber":         8.0,
				},
				"micronutrients": map[string]any{
					"vitamin_c": 15.0,
					"iron":      2.0,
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
			NutritionalInfo: _createNutritionalInfo(map[string]any{
				"calories": 350,
				"macronutrients": map[string]any{
					"protein":       35.0,
					"carbohydrates": 15.0,
					"fat":           18.0,
					"fiber":         5.0,
				},
				"micronutrients": map[string]any{
					"vitamin_a": 120.0,
					"vitamin_c": 25.0,
					"iron":      3.0,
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
			NutritionalInfo: _createNutritionalInfo(map[string]any{
				"calories": 420,
				"macronutrients": map[string]any{
					"protein":       16.0,
					"carbohydrates": 65.0,
					"fat":           12.0,
					"fiber":         10.0,
				},
				"micronutrients": map[string]any{
					"vitamin_k": 85.0,
					"folate":    45.0,
					"magnesium": 120.0,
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
			NutritionalInfo: _createNutritionalInfo(map[string]any{
				"calories": 180,
				"macronutrients": map[string]any{
					"protein":       15.0,
					"carbohydrates": 12.0,
					"fat":           8.0,
					"fiber":         2.0,
				},
				"micronutrients": map[string]any{
					"calcium":   200.0,
					"vitamin_b": 12.0,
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
			NutritionalInfo: _createNutritionalInfo(map[string]any{
				"calories": 450,
				"macronutrients": map[string]any{
					"protein":       40.0,
					"carbohydrates": 35.0,
					"fat":           18.0,
					"fiber":         6.0,
				},
				"micronutrients": map[string]any{
					"omega_3":   2.0,
					"vitamin_d": 15.0,
					"vitamin_a": 180.0,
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
			NutritionalInfo: _createNutritionalInfo(map[string]any{
				"calories": 320,
				"macronutrients": map[string]any{
					"protein":       18.0,
					"carbohydrates": 25.0,
					"fat":           15.0,
					"fiber":         8.0,
				},
				"micronutrients": map[string]any{
					"iron":    3.0,
					"calcium": 150.0,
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
			NutritionalInfo: _createNutritionalInfo(map[string]any{
				"calories": 280,
				"macronutrients": map[string]any{
					"protein":       8.0,
					"carbohydrates": 30.0,
					"fat":           18.0,
					"fiber":         12.0,
				},
				"micronutrients": map[string]any{
					"vitamin_k": 25.0,
					"folate":    80.0,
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
			NutritionalInfo: _createNutritionalInfo(map[string]any{
				"calories": 220,
				"macronutrients": map[string]any{
					"protein":       25.0,
					"carbohydrates": 15.0,
					"fat":           6.0,
					"fiber":         4.0,
				},
				"micronutrients": map[string]any{
					"vitamin_c": 60.0,
					"calcium":   300.0,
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
			NutritionalInfo: _createNutritionalInfo(map[string]any{
				"calories": 380,
				"macronutrients": map[string]any{
					"protein":       20.0,
					"carbohydrates": 45.0,
					"fat":           14.0,
					"fiber":         6.0,
				},
				"micronutrients": map[string]any{
					"vitamin_a": 100.0,
					"iron":      4.0,
				},
				"serving_size": "1 wrap",
			}),
			Allergens:       []string{"gluten"},
			DietaryTags:     []string{"vegetarian", "balanced"},
			PreparationTime: 12,
			DifficultyLevel: "easy",
		},
		{
			ID:       uuid.New(),
			Name:     "Scrambled Eggs with Spinach",
			Category: "breakfast",
			Cuisine:  []string{"American", "Healthy"},
			NutritionalInfo: _createNutritionalInfo(map[string]any{
				"calories": 200,
				"macronutrients": map[string]any{
					"protein":       18.0,
					"carbohydrates": 5.0,
					"fat":           12.0,
					"fiber":         2.0,
				},
				"micronutrients": map[string]any{
					"vitamin_a": 150.0,
					"iron":      3.0,
					"folate":    40.0,
				},
				"serving_size": "2 eggs with spinach",
			}),
			Allergens:       []string{"eggs"},
			DietaryTags:     []string{"vegetarian", "high-protein", "low-carb", "keto"},
			PreparationTime: 8,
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

func _seedTestUser() {
	// Hash password
	hashedPassword, err := bcrypt.GenerateFromPassword([]byte("password123"), bcrypt.DefaultCost)
	if err != nil {
		log.Fatal("Error hashing password:", err)
	}

	// Create test user
	testUser := models.User{
		ID:           uuid.MustParse("550e8400-e29b-41d4-a716-446655440001"),
		Email:        "test@example.com",
		PasswordHash: string(hashedPassword),
	}

	// Create or update user
	if err := database.DB.Save(&testUser).Error; err != nil {
		log.Printf("Error creating test user: %v", err)
		return
	}

	// Create test user profile
	testProfile := models.UserProfile{
		UserID:              testUser.ID,
		Age:                 28,
		Gender:              "male",
		Height:              175.0,
		Weight:              70.0,
		ActivityLevel:       "moderate",
		DietaryPreferences:  []string{"balanced", "high-protein"},
		Allergies:           []string{},
		CulturalPreferences: []string{"Mediterranean", "American"},
		HealthGoals:         []string{"muscle-gain", "maintain-weight"},
	}

	// Create or update profile
	if err := database.DB.Save(&testProfile).Error; err != nil {
		log.Printf("Error creating test profile: %v", err)
		return
	}

	log.Printf("Created test user: %s with profile", testUser.Email)
	log.Printf("User ID: %s", testUser.ID)
}

func _createNutritionalInfo(data map[string]interface{}) []byte {
	jsonData, err := json.Marshal(data)
	if err != nil {
		log.Printf("Error marshaling nutritional info: %v", err)
		return []byte("{}")
	}
	return jsonData
}
