package handlers

import (
	"strconv"

	"personalized-food-backend/internal/usecases"

	"github.com/gofiber/fiber/v2"
	"github.com/google/uuid"
)

type FoodHandler struct {
	foodUseCase *usecases.FoodUseCase
}

func NewFoodHandler(foodUseCase *usecases.FoodUseCase) *FoodHandler {
	return &FoodHandler{
		foodUseCase: foodUseCase,
	}
}

func (h *FoodHandler) CreateFood(c *fiber.Ctx) error {
	var req usecases.CreateFoodRequest
	if err := c.BodyParser(&req); err != nil {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{
			"error": "Invalid request body",
		})
	}

	food, err := h.foodUseCase.CreateFood(c.Context(), req)
	if err != nil {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{
			"error": err.Error(),
		})
	}

	return c.Status(fiber.StatusCreated).JSON(food)
}

func (h *FoodHandler) GetFood(c *fiber.Ctx) error {
	foodIDStr := c.Params("id")
	foodID, err := uuid.Parse(foodIDStr)
	if err != nil {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{
			"error": "Invalid food IDs",
		})
	}

	food, err := h.foodUseCase.GetFood(c.Context(), foodID)
	if err != nil {
		return c.Status(fiber.StatusNotFound).JSON(fiber.Map{
			"error": "Food not found",
		})
	}

	return c.JSON(food)
}

func (h *FoodHandler) GetAllFoods(c *fiber.Ctx) error {
	foods, err := h.foodUseCase.GetAllFoods(c.Context())
	if err != nil {
		return c.Status(fiber.StatusInternalServerError).JSON(fiber.Map{
			"error": err.Error(),
		})
	}

	return c.JSON(fiber.Map{
		"foods": foods,
		"count": len(foods),
	})
}

func (h *FoodHandler) SearchFoods(c *fiber.Ctx) error {
	query := c.Query("q")
	if query == "" {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{
			"error": "Search query is required",
		})
	}

	foods, err := h.foodUseCase.SearchFoods(c.Context(), query)
	if err != nil {
		return c.Status(fiber.StatusInternalServerError).JSON(fiber.Map{
			"error": err.Error(),
		})
	}

	return c.JSON(fiber.Map{
		"foods": foods,
		"count": len(foods),
		"query": query,
	})
}

func (h *FoodHandler) GetRecommendations(c *fiber.Ctx) error {
	userIDStr := c.Query("user_id")
	if userIDStr == "" {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{
			"error": "User ID is required",
		})
	}

	userID, err := uuid.Parse(userIDStr)
	if err != nil {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{
			"error": "Invalid user ID",
		})
	}

	mealType := c.Query("meal_type", "lunch")
	countStr := c.Query("count", "5")
	count, err := strconv.Atoi(countStr)
	if err != nil {
		count = 5
	}

	req := usecases.RecommendationRequest{
		UserID:   userID,
		MealType: mealType,
		Count:    count,
	}

	recommendations, err := h.foodUseCase.GetRecommendations(c.Context(), req)
	if err != nil {
		return c.Status(fiber.StatusInternalServerError).JSON(fiber.Map{
			"error": err.Error(),
		})
	}

	return c.JSON(fiber.Map{
		"recommendations": recommendations,
		"count":           len(recommendations),
		"meal_type":       mealType,
	})
}

func (h *FoodHandler) SubmitFeedback(c *fiber.Ctx) error {
	var req usecases.SubmitFeedbackRequest
	if err := c.BodyParser(&req); err != nil {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{
			"error": "Invalid request body",
		})
	}

	feedback, err := h.foodUseCase.SubmitFeedback(c.Context(), req)
	if err != nil {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{
			"error": err.Error(),
		})
	}

	return c.Status(fiber.StatusCreated).JSON(feedback)
}

func (h *FoodHandler) GetUserFeedback(c *fiber.Ctx) error {
	userIDStr := c.Params("userId")
	userID, err := uuid.Parse(userIDStr)
	if err != nil {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{
			"error": "Invalid user ID",
		})
	}

	feedback, err := h.foodUseCase.GetUserFeedback(c.Context(), userID)
	if err != nil {
		return c.Status(fiber.StatusInternalServerError).JSON(fiber.Map{
			"error": err.Error(),
		})
	}

	return c.JSON(fiber.Map{
		"feedback": feedback,
		"count":    len(feedback),
	})
}
