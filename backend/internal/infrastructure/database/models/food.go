package models

import (
	"time"

	"github.com/google/uuid"
	"github.com/lib/pq"
	"gorm.io/datatypes"
	"gorm.io/gorm"
)

type Food struct {
	ID              uuid.UUID      `gorm:"type:uuid;primary_key;default:gen_random_uuid()" json:"id"`
	Name            string         `gorm:"not null" json:"name"`
	Category        string         `json:"category"`
	Cuisine         pq.StringArray `gorm:"type:text[]" json:"cuisine"`
	NutritionalInfo datatypes.JSON `json:"nutritional_info"`
	Allergens       pq.StringArray `gorm:"type:text[]" json:"allergens"`
	DietaryTags     pq.StringArray `gorm:"type:text[]" json:"dietary_tags"`
	PreparationTime int            `json:"preparation_time"`
	DifficultyLevel string         `json:"difficulty_level"`
	CreatedAt       time.Time      `json:"created_at"`
	UpdatedAt       time.Time      `json:"updated_at"`
}

func (f *Food) BeforeCreate(tx *gorm.DB) error {
	if f.ID == uuid.Nil {
		f.ID = uuid.New()
	}
	return nil
}
