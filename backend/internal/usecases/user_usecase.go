package usecases

import (
	"context"
	"errors"

	"personalized-food-backend/internal/domain/entities"
	"personalized-food-backend/internal/domain/repositories"
	"personalized-food-backend/internal/utils"

	"github.com/google/uuid"
	"golang.org/x/crypto/bcrypt"
)

type UserUseCase struct {
	userRepo repositories.UserRepository
}

func NewUserUseCase(userRepo repositories.UserRepository) *UserUseCase {
	return &UserUseCase{
		userRepo: userRepo,
	}
}

type CreateUserRequest struct {
	Email    string `json:"email"`
	Password string `json:"password"`
}

type CreateUserResponse struct {
	User *entities.User `json:"user"`
}

type LoginRequest struct {
	Email    string `json:"email"`
	Password string `json:"password"`
}

type LoginResponse struct {
	User         *entities.User `json:"user"`
	Token        string         `json:"token"`
	RefreshToken string         `json:"refresh_token"`
}

type CreateProfileRequest struct {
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
}

type RefreshTokenRequest struct {
	RefreshToken string `json:"refresh_token"`
}

type RefreshTokenResponse struct {
	Token        string `json:"token"`
	RefreshToken string `json:"refresh_token"`
}

func (uc *UserUseCase) CreateUser(ctx context.Context, req CreateUserRequest) (*CreateUserResponse, error) {
	// Check if user already exists
	existingUser, _ := uc.userRepo.GetByEmail(ctx, req.Email)
	if existingUser != nil {
		return nil, errors.New("user already exists")
	}

	// Hash password
	hashedPassword, err := bcrypt.GenerateFromPassword([]byte(req.Password), bcrypt.DefaultCost)
	if err != nil {
		return nil, err
	}

	user := &entities.User{
		ID:           uuid.New(),
		Email:        req.Email,
		PasswordHash: string(hashedPassword),
	}

	if err := uc.userRepo.Create(ctx, user); err != nil {
		return nil, err
	}

	return &CreateUserResponse{User: user}, nil
}

func (uc *UserUseCase) Login(ctx context.Context, req LoginRequest) (*LoginResponse, error) {
	user, err := uc.userRepo.GetByEmail(ctx, req.Email)
	if err != nil {
		return nil, errors.New("invalid credentials")
	}

	if err := bcrypt.CompareHashAndPassword([]byte(user.PasswordHash), []byte(req.Password)); err != nil {
		return nil, errors.New("invalid credentials")
	}

	// Generate JWT tokens
	token, err := utils.GenerateToken(user.ID, user.Email)
	if err != nil {
		return nil, errors.New("failed to generate token")
	}

	refreshToken, err := utils.GenerateRefreshToken(user.ID, user.Email)
	if err != nil {
		return nil, errors.New("failed to generate refresh token")
	}

	return &LoginResponse{
		User:         user,
		Token:        token,
		RefreshToken: refreshToken,
	}, nil
}

func (uc *UserUseCase) GetUser(ctx context.Context, userID uuid.UUID) (*entities.User, error) {
	return uc.userRepo.GetByID(ctx, userID)
}

func (uc *UserUseCase) CreateProfile(ctx context.Context, req CreateProfileRequest) (*entities.UserProfile, error) {
	profile := &entities.UserProfile{
		UserID:              req.UserID,
		Age:                 req.Age,
		Gender:              req.Gender,
		Height:              req.Height,
		Weight:              req.Weight,
		ActivityLevel:       req.ActivityLevel,
		DietaryPreferences:  req.DietaryPreferences,
		Allergies:           req.Allergies,
		CulturalPreferences: req.CulturalPreferences,
		HealthGoals:         req.HealthGoals,
	}

	if err := uc.userRepo.CreateProfile(ctx, profile); err != nil {
		return nil, err
	}

	return profile, nil
}

func (uc *UserUseCase) GetProfile(ctx context.Context, userID uuid.UUID) (*entities.UserProfile, error) {
	return uc.userRepo.GetProfile(ctx, userID)
}

func (uc *UserUseCase) UpdateProfile(ctx context.Context, profile *entities.UserProfile) error {
	return uc.userRepo.UpdateProfile(ctx, profile)
}

func (uc *UserUseCase) RefreshToken(ctx context.Context, req RefreshTokenRequest) (*RefreshTokenResponse, error) {
	claims, err := utils.ValidateToken(req.RefreshToken)
	if err != nil {
		return nil, errors.New("invalid refresh token")
	}

	// Generate new tokens
	token, err := utils.GenerateToken(claims.UserID, claims.Email)
	if err != nil {
		return nil, errors.New("failed to generate token")
	}

	refreshToken, err := utils.GenerateRefreshToken(claims.UserID, claims.Email)
	if err != nil {
		return nil, errors.New("failed to generate refresh token")
	}

	return &RefreshTokenResponse{
		Token:        token,
		RefreshToken: refreshToken,
	}, nil
}
