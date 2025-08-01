# Personalized Food Recommendation System

A full-stack application that provides personalized food recommendations based on user preferences, dietary restrictions, and health goals.

## Architecture

- **Backend**: Go with Fiber framework and clean architecture
- **Mobile**: Flutter with Bloc pattern for state management
- **Database**: PostgreSQL with GORM ORM
- **API**: RESTful API with JSON responses

## Project Structure

```
├── backend/                 # Go backend application
│   ├── internal/
│   │   ├── domain/         # Domain entities and repository interfaces
│   │   ├── usecases/       # Business logic layer
│   │   ├── handlers/       # HTTP handlers
│   │   └── infrastructure/ # Database models and implementations
│   ├── scripts/            # Database seeding scripts
│   └── main.go            # Application entry point
├── mobile/                 # Flutter mobile application
│   ├── lib/
│   │   ├── core/          # Dependency injection and utilities
│   │   ├── data/          # Data sources and repositories
│   │   ├── domain/        # Domain entities and use cases
│   │   └── presentation/  # UI components and state management
│   └── pubspec.yaml       # Flutter dependencies
├── docker-compose.yml     # PostgreSQL database setup
└── init.sql              # Database initialization
```

## Features Implemented

### Backend API Endpoints

#### User Management
- `POST /api/v1/users/register` - Register new user
- `POST /api/v1/users/login` - User login
- `GET /api/v1/users/:id` - Get user details
- `POST /api/v1/users/:id/profile` - Create user profile
- `GET /api/v1/users/:id/profile` - Get user profile

#### Food Management
- `POST /api/v1/foods/` - Create new food item
- `GET /api/v1/foods/` - Get all foods
- `GET /api/v1/foods/:id` - Get specific food
- `GET /api/v1/foods/search?q=query` - Search foods
- `GET /api/v1/foods/recommendations?user_id=uuid&meal_type=lunch&count=5` - Get personalized recommendations

### Mobile App Features
- User authentication (registration/login)
- User profile management
- Food recommendations display
- Search functionality
- Clean UI with Material Design

## Database Models

### User
- ID, Email, Password (hashed)
- Created/Updated timestamps

### UserProfile
- Demographics (age, gender, height, weight, activity level)
- Dietary preferences and restrictions
- Allergies and cultural preferences
- Health goals

### Food
- Basic info (name, category, cuisine)
- Nutritional information (calories, macros, micros)
- Allergens and dietary tags
- Preparation time and difficulty

## Getting Started

### Prerequisites

- **Go** 1.21+
- **Flutter** 3.0+
- **PostgreSQL** 13+
- **Redis** 6+
- **Docker** (optional)

### Go Environment Setup

If you encounter `cannot find GOROOT directory` error, run the setup script:

```bash
# Set up Go environment for current session
source ./setup-go-env.sh

# Or manually set environment variables
export GOROOT=/Users/$(whoami)/go
export GOPATH=/Users/$(whoami)/go-workspace
export PATH=$GOROOT/bin:$GOPATH/bin:$PATH
```

To make this permanent, add these lines to your `~/.zshrc` or `~/.bash_profile`:
```bash
export GOROOT=/Users/$(whoami)/go
export GOPATH=/Users/$(whoami)/go-workspace
export PATH=$GOROOT/bin:$GOPATH/bin:$PATH
```

### Backend Setup
1. Start PostgreSQL database:
   ```bash
   docker-compose up -d
   ```

2. Run the backend:
   ```bash
   cd backend
   go run main.go
   ```

3. Seed sample data:
   ```bash
   go run scripts/seed_data.go
   ```

### Mobile Setup
1. Get Flutter dependencies:
   ```bash
   cd mobile
   flutter pub get
   ```

2. Run the mobile app:
   ```bash
   flutter run
   ```

## API Testing

Use the provided test script to verify API functionality:
```bash
chmod +x test_api.sh
./test_api.sh
```

## Environment Variables

The backend supports the following environment variables:
- `DB_HOST` (default: localhost)
- `DB_PORT` (default: 5432)
- `DB_USER` (default: postgres)
- `DB_PASSWORD` (default: password)
- `DB_NAME` (default: personalized_food)
- `DB_SSLMODE` (default: disable)

## Next Steps

This MVP provides the foundation for:
- Advanced recommendation algorithms
- Machine learning integration
- Real-time notifications
- Social features
- Meal planning capabilities