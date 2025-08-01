package entities

import (
	"time"

	"github.com/google/uuid"
)

type User struct {
	ID           uuid.UUID    `json:"id"`
	Email        string       `json:"email"`
	PasswordHash string       `json:"-"`
	CreatedAt    time.Time    `json:"created_at"`
	UpdatedAt    time.Time    `json:"updated_at"`
	Profile      *UserProfile `json:"profile,omitempty"`
}

type UserProfile struct {
	UserID              uuid.UUID `json:"user_id"`
	Age                 int       `json:"age"`
	Gender              string    `json:"gender"`
	Height              float64   `json:"height"`
	Weight              float64   `json:"weight"`
	ActivityLevel       string    `json:"activity_level"`
	DietaryPreferences  []string  `json:"dietary_preferences"`
	Allergies           []string  `json:"allergies"`
	CulturalPreferences []string  `json:"cultural_preferences"`
	HealthGoals         []string  `json:"health_goals"`
	CreatedAt           time.Time `json:"created_at"`
	UpdatedAt           time.Time `json:"updated_at"`
}

type Demographics struct {
	Age           int     `json:"age"`
	Gender        string  `json:"gender"`
	Height        float64 `json:"height"`
	Weight        float64 `json:"weight"`
	ActivityLevel string  `json:"activity_level"`
}
