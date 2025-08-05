package repositories

import (
	"context"
	"encoding/json"

	"personalized-food-backend/internal/domain/entities"
	"personalized-food-backend/internal/domain/repositories"
	"personalized-food-backend/internal/infrastructure/database/models"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

type foodRepositoryImpl struct {
	db *gorm.DB
}

func NewFoodRepository(db *gorm.DB) repositories.FoodRepository {
	return &foodRepositoryImpl{db: db}
}

func (r *foodRepositoryImpl) Create(ctx context.Context, food *entities.Food) error {
	nutritionalInfoJSON, err := json.Marshal(food.NutritionalInfo)
	if err != nil {
		return err
	}

	dbFood := &models.Food{
		ID:              food.ID,
		Name:            food.Name,
		Category:        food.Category,
		Cuisine:         food.Cuisine,
		NutritionalInfo: nutritionalInfoJSON,
		Allergens:       food.Allergens,
		DietaryTags:     food.DietaryTags,
		PreparationTime: food.PreparationTime,
		DifficultyLevel: food.Difficulty,
	}

	if err := r.db.WithContext(ctx).Create(dbFood).Error; err != nil {
		return err
	}

	food.ID = dbFood.ID
	food.CreatedAt = dbFood.CreatedAt
	food.UpdatedAt = dbFood.UpdatedAt
	return nil
}

func (r *foodRepositoryImpl) GetByID(ctx context.Context, id uuid.UUID) (*entities.Food, error) {
	var dbFood models.Food
	if err := r.db.WithContext(ctx).First(&dbFood, "id = ?", id).Error; err != nil {
		return nil, err
	}

	return r.mapToEntity(&dbFood)
}

func (r *foodRepositoryImpl) GetAll(ctx context.Context) ([]entities.Food, error) {
	var dbFoods []models.Food
	if err := r.db.WithContext(ctx).Find(&dbFoods).Error; err != nil {
		return nil, err
	}

	foods := make([]entities.Food, len(dbFoods))
	for i, dbFood := range dbFoods {
		food, err := r.mapToEntity(&dbFood)
		if err != nil {
			return nil, err
		}
		foods[i] = *food
	}

	return foods, nil
}

func (r *foodRepositoryImpl) GetByCategory(ctx context.Context, category string) ([]entities.Food, error) {
	var dbFoods []models.Food
	if err := r.db.WithContext(ctx).Where("category = ?", category).Find(&dbFoods).Error; err != nil {
		return nil, err
	}

	foods := make([]entities.Food, len(dbFoods))
	for i, dbFood := range dbFoods {
		food, err := r.mapToEntity(&dbFood)
		if err != nil {
			return nil, err
		}
		foods[i] = *food
	}

	return foods, nil
}

func (r *foodRepositoryImpl) Search(ctx context.Context, query string) ([]entities.Food, error) {
	var dbFoods []models.Food
	searchPattern := "%" + query + "%"
	if err := r.db.WithContext(ctx).Where("name ILIKE ?", searchPattern).Find(&dbFoods).Error; err != nil {
		return nil, err
	}

	foods := make([]entities.Food, len(dbFoods))
	for i, dbFood := range dbFoods {
		food, err := r.mapToEntity(&dbFood)
		if err != nil {
			return nil, err
		}
		foods[i] = *food
	}

	return foods, nil
}

func (r *foodRepositoryImpl) Update(ctx context.Context, food *entities.Food) error {
	nutritionalInfoJSON, err := json.Marshal(food.NutritionalInfo)
	if err != nil {
		return err
	}

	dbFood := &models.Food{
		ID:              food.ID,
		Name:            food.Name,
		Category:        food.Category,
		Cuisine:         food.Cuisine,
		NutritionalInfo: nutritionalInfoJSON,
		Allergens:       food.Allergens,
		DietaryTags:     food.DietaryTags,
		PreparationTime: food.PreparationTime,
		DifficultyLevel: food.Difficulty,
	}

	return r.db.WithContext(ctx).Save(dbFood).Error
}

func (r *foodRepositoryImpl) Delete(ctx context.Context, id uuid.UUID) error {
	return r.db.WithContext(ctx).Delete(&models.Food{}, "id = ?", id).Error
}

func (r *foodRepositoryImpl) CreateFeedback(ctx context.Context, feedback *entities.FoodFeedback) error {
	dbFeedback := &models.FoodFeedback{
		ID:       feedback.ID,
		UserID:   feedback.UserID,
		FoodID:   feedback.FoodID,
		Rating:   feedback.Rating,
		Comment:  feedback.Comment,
		MealType: feedback.MealType,
	}

	if err := r.db.WithContext(ctx).Create(dbFeedback).Error; err != nil {
		return err
	}

	feedback.ID = dbFeedback.ID
	feedback.CreatedAt = dbFeedback.CreatedAt
	return nil
}

func (r *foodRepositoryImpl) GetFeedbackByUser(ctx context.Context, userID uuid.UUID) ([]entities.FoodFeedback, error) {
	var dbFeedbacks []models.FoodFeedback
	if err := r.db.WithContext(ctx).Where("user_id = ?", userID).Find(&dbFeedbacks).Error; err != nil {
		return nil, err
	}

	feedbacks := make([]entities.FoodFeedback, len(dbFeedbacks))
	for i, dbFeedback := range dbFeedbacks {
		feedbacks[i] = entities.FoodFeedback{
			ID:        dbFeedback.ID,
			UserID:    dbFeedback.UserID,
			FoodID:    dbFeedback.FoodID,
			Rating:    dbFeedback.Rating,
			Comment:   dbFeedback.Comment,
			MealType:  dbFeedback.MealType,
			CreatedAt: dbFeedback.CreatedAt,
		}
	}

	return feedbacks, nil
}

func (r *foodRepositoryImpl) GetFeedbackByFood(ctx context.Context, foodID uuid.UUID) ([]entities.FoodFeedback, error) {
	var dbFeedbacks []models.FoodFeedback
	if err := r.db.WithContext(ctx).Where("food_id = ?", foodID).Find(&dbFeedbacks).Error; err != nil {
		return nil, err
	}

	feedbacks := make([]entities.FoodFeedback, len(dbFeedbacks))
	for i, dbFeedback := range dbFeedbacks {
		feedbacks[i] = entities.FoodFeedback{
			ID:        dbFeedback.ID,
			UserID:    dbFeedback.UserID,
			FoodID:    dbFeedback.FoodID,
			Rating:    dbFeedback.Rating,
			Comment:   dbFeedback.Comment,
			MealType:  dbFeedback.MealType,
			CreatedAt: dbFeedback.CreatedAt,
		}
	}

	return feedbacks, nil
}

func (r *foodRepositoryImpl) mapToEntity(dbFood *models.Food) (*entities.Food, error) {
	var nutritionalInfo entities.NutritionalInfo
	if err := json.Unmarshal(dbFood.NutritionalInfo, &nutritionalInfo); err != nil {
		return nil, err
	}

	return &entities.Food{
		ID:              dbFood.ID,
		Name:            dbFood.Name,
		Category:        dbFood.Category,
		Cuisine:         dbFood.Cuisine,
		NutritionalInfo: nutritionalInfo,
		Allergens:       dbFood.Allergens,
		DietaryTags:     dbFood.DietaryTags,
		PreparationTime: dbFood.PreparationTime,
		Difficulty:      dbFood.DifficultyLevel,
		CreatedAt:       dbFood.CreatedAt,
		UpdatedAt:       dbFood.UpdatedAt,
	}, nil
}
