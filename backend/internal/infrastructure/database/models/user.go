package models

import (
	"time"

	"github.com/google/uuid"
	"github.com/lib/pq"
	"gorm.io/gorm"
)

type User struct {
	ID           uuid.UUID `gorm:"type:uuid;primary_key;default:gen_random_uuid()" json:"id"`
	Email        string    `gorm:"uniqueIndex;not null" json:"email"`
	PasswordHash string    `gorm:"not null" json:"-"`
	CreatedAt    time.Time `json:"created_at"`
	UpdatedAt    time.Time `json:"updated_at"`

	// Associations
	Profile *UserProfile `gorm:"foreignKey:UserID" json:"profile,omitempty"`
}

type UserProfile struct {
	UserID              uuid.UUID      `gorm:"type:uuid;primary_key" json:"user_id"`
	Age                 int            `json:"age"`
	Gender              string         `json:"gender"`
	Height              float64        `json:"height"`
	Weight              float64        `json:"weight"`
	ActivityLevel       string         `json:"activity_level"`
	DietaryPreferences  pq.StringArray `gorm:"type:text[]" json:"dietary_preferences"`
	Allergies           pq.StringArray `gorm:"type:text[]" json:"allergies"`
	CulturalPreferences pq.StringArray `gorm:"type:text[]" json:"cultural_preferences"`
	HealthGoals         pq.StringArray `gorm:"type:text[]" json:"health_goals"`
	CreatedAt           time.Time      `json:"created_at"`
	UpdatedAt           time.Time      `json:"updated_at"`

	// Associations
	User User `gorm:"foreignKey:UserID" json:"user,omitempty"`
}

func (u *User) BeforeCreate(tx *gorm.DB) error {
	if u.ID == uuid.Nil {
		u.ID = uuid.New()
	}
	return nil
}
