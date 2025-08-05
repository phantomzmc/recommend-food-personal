package main

import (
	"log"
	"os"

	"personalized-food-backend/internal/handlers"
	"personalized-food-backend/internal/infrastructure/database"
	"personalized-food-backend/internal/infrastructure/repositories"
	"personalized-food-backend/internal/middleware"
	"personalized-food-backend/internal/usecases"

	"github.com/gofiber/fiber/v2"
	"github.com/gofiber/fiber/v2/middleware/cors"
	"github.com/gofiber/fiber/v2/middleware/logger"
)

func main() {
	// Connect to database
	database.Connect()
	database.Migrate()

	// Initialize repositories
	userRepo := repositories.NewUserRepository(database.DB)
	foodRepo := repositories.NewFoodRepository(database.DB)

	// Initialize use cases
	userUseCase := usecases.NewUserUseCase(userRepo)
	foodUseCase := usecases.NewFoodUseCase(foodRepo, userRepo)

	// Initialize handlers
	userHandler := handlers.NewUserHandler(userUseCase)
	foodHandler := handlers.NewFoodHandler(foodUseCase)

	// Initialize Fiber app
	app := fiber.New(fiber.Config{
		ErrorHandler: func(c *fiber.Ctx, err error) error {
			code := fiber.StatusInternalServerError
			if e, ok := err.(*fiber.Error); ok {
				code = e.Code
			}
			return c.Status(code).JSON(fiber.Map{
				"error": err.Error(),
			})
		},
	})

	// Middleware
	app.Use(logger.New())
	app.Use(cors.New(cors.Config{
		AllowOrigins: "*",
		AllowMethods: "GET,POST,PUT,DELETE,OPTIONS",
		AllowHeaders: "Origin,Content-Type,Accept,Authorization",
	}))

	// Health check
	app.Get("/health", func(c *fiber.Ctx) error {
		return c.JSON(fiber.Map{
			"status":  "ok",
			"message": "Personalized Food API is running",
		})
	})

	// API routes
	api := app.Group("/api/v1")

	// Auth routes (public)
	auth := api.Group("/auth")
	auth.Post("/register", userHandler.Register)
	auth.Post("/login", userHandler.Login)
	auth.Post("/refresh", userHandler.RefreshToken)

	// User routes (protected)
	users := api.Group("/users")
	users.Use(middleware.AuthMiddleware()) // Protect all user routes
	users.Get("/:id", userHandler.GetUser)
	users.Post("/:id/profile", userHandler.CreateProfile)
	users.Get("/:id/profile", userHandler.GetProfile)
	users.Put("/:id/profile", userHandler.UpdateProfile)

	// Food routes
	food := api.Group("/food")
	food.Get("/:id", foodHandler.GetFood)

	// Foods routes
	foods := api.Group("/foods")
	foods.Post("/", foodHandler.CreateFood)
	foods.Get("/", foodHandler.GetAllFoods)
	foods.Get("/search", foodHandler.SearchFoods)
	foods.Get("/recommendations", foodHandler.GetRecommendations)

	// Feedback routes
	foods.Post("/feedback", foodHandler.SubmitFeedback)
	foods.Get("/feedback/user/:userId", foodHandler.GetUserFeedback)

	// Start server
	port := getPort()
	log.Printf("Server starting on port %s", port)
	log.Fatal(app.Listen(port))
}

// getPort returns the port to listen on, checking environment variable first
func getPort() string {
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}
	return ":" + port
}
