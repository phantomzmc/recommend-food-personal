package entities

import (
	"time"

	"github.com/google/uuid"
)

type Food struct {
	ID              uuid.UUID       `json:"id"`
	Name            string          `json:"name"`
	Category        string          `json:"category"`
	Cuisine         []string        `json:"cuisine"`
	NutritionalInfo NutritionalInfo `json:"nutritional_info"`
	Allergens       []string        `json:"allergens"`
	DietaryTags     []string        `json:"dietary_tags"`
	PreparationTime int             `json:"preparation_time"`
	Difficulty      string          `json:"difficulty"`
	CreatedAt       time.Time       `json:"created_at"`
	UpdatedAt       time.Time       `json:"updated_at"`
}

type NutritionalInfo struct {
	Calories       int                `json:"calories"`
	Macronutrients Macronutrients     `json:"macronutrients"`
	Micronutrients map[string]float64 `json:"micronutrients"`
	ServingSize    string             `json:"serving_size"`
}

type Macronutrients struct {
	Protein       float64 `json:"protein"`
	Carbohydrates float64 `json:"carbohydrates"`
	Fat           float64 `json:"fat"`
	Fiber         float64 `json:"fiber"`
}

type FoodRecommendation struct {
	FoodID         uuid.UUID `json:"food_id"`
	Food           *Food     `json:"food,omitempty"`
	Confidence     int       `json:"confidence"`
	NutritionalFit int       `json:"nutritional_fit"`
	PreferenceFit  int       `json:"preference_fit"`
	Reasoning      []string  `json:"reasoning"`
	MealType       string    `json:"meal_type"`
}

type FoodFeedback struct {
	ID        uuid.UUID `json:"id"`
	UserID    uuid.UUID `json:"user_id"`
	FoodID    uuid.UUID `json:"food_id"`
	Rating    int       `json:"rating"` // 1-5 stars
	Comment   string    `json:"comment,omitempty"`
	MealType  string    `json:"meal_type"`
	CreatedAt time.Time `json:"created_at"`
}
