package repositories

import (
	"context"

	"personalized-food-backend/internal/domain/entities"

	"github.com/google/uuid"
)

type FoodRepository interface {
	Create(ctx context.Context, food *entities.Food) error
	GetByID(ctx context.Context, id uuid.UUID) (*entities.Food, error)
	GetAll(ctx context.Context) ([]entities.Food, error)
	GetByCategory(ctx context.Context, category string) ([]entities.Food, error)
	Search(ctx context.Context, query string) ([]entities.Food, error)
	Update(ctx context.Context, food *entities.Food) error
	Delete(ctx context.Context, id uuid.UUID) error

	// Feedback methods
	CreateFeedback(ctx context.Context, feedback *entities.FoodFeedback) error
	GetFeedbackByUser(ctx context.Context, userID uuid.UUID) ([]entities.FoodFeedback, error)
	GetFeedbackByFood(ctx context.Context, foodID uuid.UUID) ([]entities.FoodFeedback, error)
}
