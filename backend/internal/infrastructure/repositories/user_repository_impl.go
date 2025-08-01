package repositories

import (
	"context"

	"personalized-food-backend/internal/domain/entities"
	"personalized-food-backend/internal/domain/repositories"
	"personalized-food-backend/internal/infrastructure/database/models"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

type userRepositoryImpl struct {
	db *gorm.DB
}

func NewUserRepository(db *gorm.DB) repositories.UserRepository {
	return &userRepositoryImpl{db: db}
}

func (r *userRepositoryImpl) Create(ctx context.Context, user *entities.User) error {
	dbUser := &models.User{
		ID:           user.ID,
		Email:        user.Email,
		PasswordHash: user.PasswordHash,
	}

	if err := r.db.WithContext(ctx).Create(dbUser).Error; err != nil {
		return err
	}

	user.ID = dbUser.ID
	user.CreatedAt = dbUser.CreatedAt
	user.UpdatedAt = dbUser.UpdatedAt
	return nil
}

func (r *userRepositoryImpl) GetByID(ctx context.Context, id uuid.UUID) (*entities.User, error) {
	var dbUser models.User
	if err := r.db.WithContext(ctx).Preload("Profile").First(&dbUser, "id = ?", id).Error; err != nil {
		return nil, err
	}

	user := &entities.User{
		ID:           dbUser.ID,
		Email:        dbUser.Email,
		PasswordHash: dbUser.PasswordHash,
		CreatedAt:    dbUser.CreatedAt,
		UpdatedAt:    dbUser.UpdatedAt,
	}

	if dbUser.Profile != nil {
		user.Profile = &entities.UserProfile{
			UserID:              dbUser.Profile.UserID,
			Age:                 dbUser.Profile.Age,
			Gender:              dbUser.Profile.Gender,
			Height:              dbUser.Profile.Height,
			Weight:              dbUser.Profile.Weight,
			ActivityLevel:       dbUser.Profile.ActivityLevel,
			DietaryPreferences:  dbUser.Profile.DietaryPreferences,
			Allergies:           dbUser.Profile.Allergies,
			CulturalPreferences: dbUser.Profile.CulturalPreferences,
			HealthGoals:         dbUser.Profile.HealthGoals,
			CreatedAt:           dbUser.Profile.CreatedAt,
			UpdatedAt:           dbUser.Profile.UpdatedAt,
		}
	}

	return user, nil
}

func (r *userRepositoryImpl) GetByEmail(ctx context.Context, email string) (*entities.User, error) {
	var dbUser models.User
	if err := r.db.WithContext(ctx).Preload("Profile").First(&dbUser, "email = ?", email).Error; err != nil {
		return nil, err
	}

	user := &entities.User{
		ID:           dbUser.ID,
		Email:        dbUser.Email,
		PasswordHash: dbUser.PasswordHash,
		CreatedAt:    dbUser.CreatedAt,
		UpdatedAt:    dbUser.UpdatedAt,
	}

	if dbUser.Profile != nil {
		user.Profile = &entities.UserProfile{
			UserID:              dbUser.Profile.UserID,
			Age:                 dbUser.Profile.Age,
			Gender:              dbUser.Profile.Gender,
			Height:              dbUser.Profile.Height,
			Weight:              dbUser.Profile.Weight,
			ActivityLevel:       dbUser.Profile.ActivityLevel,
			DietaryPreferences:  dbUser.Profile.DietaryPreferences,
			Allergies:           dbUser.Profile.Allergies,
			CulturalPreferences: dbUser.Profile.CulturalPreferences,
			HealthGoals:         dbUser.Profile.HealthGoals,
			CreatedAt:           dbUser.Profile.CreatedAt,
			UpdatedAt:           dbUser.Profile.UpdatedAt,
		}
	}

	return user, nil
}

func (r *userRepositoryImpl) Update(ctx context.Context, user *entities.User) error {
	dbUser := &models.User{
		ID:           user.ID,
		Email:        user.Email,
		PasswordHash: user.PasswordHash,
	}

	return r.db.WithContext(ctx).Save(dbUser).Error
}

func (r *userRepositoryImpl) Delete(ctx context.Context, id uuid.UUID) error {
	return r.db.WithContext(ctx).Delete(&models.User{}, "id = ?", id).Error
}

func (r *userRepositoryImpl) CreateProfile(ctx context.Context, profile *entities.UserProfile) error {
	dbProfile := &models.UserProfile{
		UserID:              profile.UserID,
		Age:                 profile.Age,
		Gender:              profile.Gender,
		Height:              profile.Height,
		Weight:              profile.Weight,
		ActivityLevel:       profile.ActivityLevel,
		DietaryPreferences:  profile.DietaryPreferences,
		Allergies:           profile.Allergies,
		CulturalPreferences: profile.CulturalPreferences,
		HealthGoals:         profile.HealthGoals,
	}

	if err := r.db.WithContext(ctx).Create(dbProfile).Error; err != nil {
		return err
	}

	profile.CreatedAt = dbProfile.CreatedAt
	profile.UpdatedAt = dbProfile.UpdatedAt
	return nil
}

func (r *userRepositoryImpl) GetProfile(ctx context.Context, userID uuid.UUID) (*entities.UserProfile, error) {
	var dbProfile models.UserProfile
	if err := r.db.WithContext(ctx).First(&dbProfile, "user_id = ?", userID).Error; err != nil {
		return nil, err
	}

	return &entities.UserProfile{
		UserID:              dbProfile.UserID,
		Age:                 dbProfile.Age,
		Gender:              dbProfile.Gender,
		Height:              dbProfile.Height,
		Weight:              dbProfile.Weight,
		ActivityLevel:       dbProfile.ActivityLevel,
		DietaryPreferences:  dbProfile.DietaryPreferences,
		Allergies:           dbProfile.Allergies,
		CulturalPreferences: dbProfile.CulturalPreferences,
		HealthGoals:         dbProfile.HealthGoals,
		CreatedAt:           dbProfile.CreatedAt,
		UpdatedAt:           dbProfile.UpdatedAt,
	}, nil
}

func (r *userRepositoryImpl) UpdateProfile(ctx context.Context, profile *entities.UserProfile) error {
	dbProfile := &models.UserProfile{
		UserID:              profile.UserID,
		Age:                 profile.Age,
		Gender:              profile.Gender,
		Height:              profile.Height,
		Weight:              profile.Weight,
		ActivityLevel:       profile.ActivityLevel,
		DietaryPreferences:  profile.DietaryPreferences,
		Allergies:           profile.Allergies,
		CulturalPreferences: profile.CulturalPreferences,
		HealthGoals:         profile.HealthGoals,
	}

	return r.db.WithContext(ctx).Save(dbProfile).Error
}
