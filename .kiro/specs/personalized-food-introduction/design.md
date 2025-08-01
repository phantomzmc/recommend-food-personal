# Design Document

## Overview

The Personalized Food Introduction system is a cross-platform application (mobile and web) that provides intelligent food recommendations based on user profiles, preferences, and feedback. The system uses a microservices architecture with a shared API backend, separate mobile and web frontends, and integrates with external nutrition databases and recipe services.

The core functionality revolves around a recommendation engine that considers user demographics, dietary restrictions, health goals, cultural preferences, and historical feedback to suggest appropriate foods for each meal. The system learns from user interactions to continuously improve recommendation accuracy.

## Architecture

### High-Level Architecture

```mermaid
graph TB
    subgraph "Client Applications"
        MA[Mobile App - Flutter]
        WA[Web App - Next.js]
    end
    
    subgraph "API Layer"
        AG[API Gateway - Go Fiber]
    end
    
    subgraph "Clean Architecture Layers"
        subgraph "Presentation Layer"
            UH[User Handlers]
            RH[Recommendation Handlers]
            FH[Food Handlers]
            NH[Nutrition Handlers]
            AH[Analytics Handlers]
        end
        
        subgraph "Use Case Layer"
            UU[User Use Cases]
            RU[Recommendation Use Cases]
            FU[Food Use Cases]
            NU[Nutrition Use Cases]
            AU[Analytics Use Cases]
        end
        
        subgraph "Repository Layer"
            UR[User Repository]
            FR[Food Repository]
            AR[Analytics Repository]
        end
    end
    
    subgraph "Data Layer"
        UD[(User Database - PostgreSQL)]
        FD[(Food Database - PostgreSQL)]
        RD[(Redis Cache)]
        ML[ML Models - Python/TensorFlow]
    end
    
    subgraph "External Services"
        NA[Nutrition API - USDA/Edamam]
        RA[Recipe API - Spoonacular]
    end
    
    MA --> AG
    WA --> AG
    AG --> UH
    AG --> RH
    AG --> FH
    AG --> NH
    AG --> AH
    
    UH --> UU
    RH --> RU
    FH --> FU
    NH --> NU
    AH --> AU
    
    UU --> UR
    RU --> FR
    FU --> FR
    AU --> AR
    
    UR --> UD
    FR --> FD
    AR --> UD
    AR --> FD
    RU --> RD
    RU --> ML
    NU --> NA
    FU --> RA
```

### Technology Stack

**Frontend:**
- Mobile: Flutter with Dart using MVVM architecture pattern
- Web: Next.js with TypeScript and Tailwind CSS
- State Management: Bloc pattern with flutter_bloc (recommended for complex state management and better testability), Provider as alternative
- UI Components: Material Design (Flutter), Tailwind UI components (Web)

**Backend:**
- API: Go with Fiber framework
- Architecture: Clean Architecture pattern
- Authentication: JWT with refresh tokens
- Caching: Redis
- Message Queue: Redis Streams

**Database:**
- Primary: PostgreSQL for user data and food information
- ORM: GORM for Go database operations
- Cache: Redis for session management and frequent queries
- Search: Elasticsearch for food search functionality

**Machine Learning:**
- Python with TensorFlow/Scikit-learn for recommendation algorithms
- Feature store for user preference vectors
- A/B testing framework for recommendation improvements

## Mobile Architecture (Flutter MVVM + Bloc)

### MVVM Pattern Structure

```
lib/
├── data/
│   ├── models/           # Data models
│   ├── repositories/     # Repository implementations
│   └── datasources/      # API and local data sources
├── domain/
│   ├── entities/         # Business entities
│   ├── repositories/     # Repository interfaces
│   └── usecases/         # Business logic use cases
├── presentation/
│   ├── bloc/             # Bloc state management
│   ├── pages/            # UI screens (Views)
│   ├── widgets/          # Reusable UI components
│   └── viewmodels/       # ViewModels (if using Provider)
└── core/
    ├── network/          # HTTP client setup
    ├── constants/        # App constants
    └── utils/            # Utility functions
```

### Bloc Pattern Implementation

```dart
// User Profile Bloc
class UserProfileBloc extends Bloc<UserProfileEvent, UserProfileState> {
  final GetUserProfileUseCase getUserProfileUseCase;
  final UpdateUserProfileUseCase updateUserProfileUseCase;

  UserProfileBloc({
    required this.getUserProfileUseCase,
    required this.updateUserProfileUseCase,
  }) : super(UserProfileInitial()) {
    on<LoadUserProfile>(_onLoadUserProfile);
    on<UpdateUserProfile>(_onUpdateUserProfile);
  }

  Future<void> _onLoadUserProfile(
    LoadUserProfile event,
    Emitter<UserProfileState> emit,
  ) async {
    emit(UserProfileLoading());
    try {
      final profile = await getUserProfileUseCase(event.userId);
      emit(UserProfileLoaded(profile));
    } catch (e) {
      emit(UserProfileError(e.toString()));
    }
  }
}

// Recommendation Bloc
class RecommendationBloc extends Bloc<RecommendationEvent, RecommendationState> {
  final GetRecommendationsUseCase getRecommendationsUseCase;
  final SubmitFeedbackUseCase submitFeedbackUseCase;

  RecommendationBloc({
    required this.getRecommendationsUseCase,
    required this.submitFeedbackUseCase,
  }) : super(RecommendationInitial());
}
```

## Components and Interfaces

### User Service

**Responsibilities:**
- User registration and authentication
- Profile management and preferences
- Health goal tracking
- Cross-platform data synchronization

**Key Interfaces:**
```go
// Domain Entities
type UserProfile struct {
    ID           string                    `json:"id"`
    Demographics Demographics             `json:"demographics"`
    Preferences  DietaryPreferences       `json:"dietary_preferences"`
    Allergies    []string                 `json:"allergies"`
    Cultural     []string                 `json:"cultural_preferences"`
    HealthGoals  []HealthGoal             `json:"health_goals"`
    Nutritional  NutritionalRequirements  `json:"nutritional_needs"`
}

type Demographics struct {
    Age           int     `json:"age"`
    Gender        string  `json:"gender"`
    Height        float64 `json:"height"`
    Weight        float64 `json:"weight"`
    ActivityLevel string  `json:"activity_level"`
}

// Repository Interface
type UserRepository interface {
    Create(ctx context.Context, user *UserProfile) error
    GetByID(ctx context.Context, id string) (*UserProfile, error)
    Update(ctx context.Context, user *UserProfile) error
    Delete(ctx context.Context, id string) error
}

// Use Case Interface
type UserUseCase interface {
    CreateProfile(ctx context.Context, req CreateProfileRequest) (*UserProfile, error)
    GetProfile(ctx context.Context, userID string) (*UserProfile, error)
    UpdatePreferences(ctx context.Context, req UpdatePreferencesRequest) error
}
```

### Recommendation Service

**Responsibilities:**
- Generate personalized food recommendations
- Apply dietary restrictions and preferences
- Balance nutritional requirements across meals
- Learn from user feedback using ML algorithms

**Key Interfaces:**
```go
// Domain Entities
type RecommendationRequest struct {
    UserID                string                    `json:"user_id"`
    MealType             string                    `json:"meal_type"`
    TargetDate           time.Time                 `json:"target_date"`
    NutritionalConstraints *NutritionalConstraints `json:"nutritional_constraints,omitempty"`
    ExcludeIngredients   []string                  `json:"exclude_ingredients,omitempty"`
}

type FoodRecommendation struct {
    FoodID        string   `json:"food_id"`
    Confidence    float64  `json:"confidence"`
    NutritionalFit float64 `json:"nutritional_fit"`
    PreferenceFit float64  `json:"preference_fit"`
    Reasoning     []string `json:"reasoning"`
    Alternatives  []string `json:"alternatives"`
}

// Use Case Interface
type RecommendationUseCase interface {
    GetRecommendations(ctx context.Context, req RecommendationRequest) ([]FoodRecommendation, error)
    RecordFeedback(ctx context.Context, userID, foodID string, rating int, details map[string]interface{}) error
    UpdatePreferences(ctx context.Context, userID string, feedback []FeedbackData) error
}
```

### Food Service

**Responsibilities:**
- Manage food database and metadata
- Integrate with external recipe APIs
- Handle food search and filtering
- Maintain nutritional information

**Key Interfaces:**
```go
// Domain Entities
type Food struct {
    ID              string          `json:"id"`
    Name            string          `json:"name"`
    Category        string          `json:"category"`
    Cuisine         []string        `json:"cuisine"`
    NutritionalInfo NutritionalInfo `json:"nutritional_info"`
    Allergens       []string        `json:"allergens"`
    DietaryTags     []string        `json:"dietary_tags"`
    PreparationTime int             `json:"preparation_time"`
    Difficulty      string          `json:"difficulty"`
    Recipes         []Recipe        `json:"recipes"`
}

type NutritionalInfo struct {
    Calories       int                    `json:"calories"`
    Macronutrients Macronutrients        `json:"macronutrients"`
    Micronutrients map[string]float64    `json:"micronutrients"`
    ServingSize    string                `json:"serving_size"`
}

type Macronutrients struct {
    Protein       float64 `json:"protein"`
    Carbohydrates float64 `json:"carbohydrates"`
    Fat           float64 `json:"fat"`
    Fiber         float64 `json:"fiber"`
}

// Repository Interface
type FoodRepository interface {
    GetByID(ctx context.Context, id string) (*Food, error)
    Search(ctx context.Context, query SearchQuery) ([]Food, error)
    GetByCategory(ctx context.Context, category string) ([]Food, error)
    Create(ctx context.Context, food *Food) error
    Update(ctx context.Context, food *Food) error
}

// Use Case Interface
type FoodUseCase interface {
    SearchFoods(ctx context.Context, query string, filters SearchFilters) ([]Food, error)
    GetFoodDetails(ctx context.Context, foodID string) (*Food, error)
    GetRecipes(ctx context.Context, foodID string) ([]Recipe, error)
}
```

### Analytics Service

**Responsibilities:**
- Track user interactions and feedback
- Generate insights for recommendation improvement
- Monitor system performance and user engagement
- Support A/B testing for new features

## Data Models

### User Data Model (GORM)

```go
// GORM Models
type User struct {
    ID           string    `gorm:"type:uuid;primary_key;default:gen_random_uuid()" json:"id"`
    Email        string    `gorm:"uniqueIndex;not null" json:"email"`
    PasswordHash string    `gorm:"not null" json:"-"`
    CreatedAt    time.Time `json:"created_at"`
    UpdatedAt    time.Time `json:"updated_at"`
    
    // Associations
    Profile  UserProfile   `gorm:"foreignKey:UserID" json:"profile,omitempty"`
    Feedback []UserFeedback `gorm:"foreignKey:UserID" json:"feedback,omitempty"`
    MealPlans []MealPlan    `gorm:"foreignKey:UserID" json:"meal_plans,omitempty"`
}

type UserProfile struct {
    UserID              string                 `gorm:"type:uuid;primary_key" json:"user_id"`
    Age                 int                    `json:"age"`
    Gender              string                 `json:"gender"`
    Height              float64                `json:"height"`
    Weight              float64                `json:"weight"`
    ActivityLevel       string                 `json:"activity_level"`
    DietaryPreferences  datatypes.JSON         `json:"dietary_preferences"`
    Allergies           pq.StringArray         `gorm:"type:text[]" json:"allergies"`
    CulturalPreferences pq.StringArray         `gorm:"type:text[]" json:"cultural_preferences"`
    HealthGoals         datatypes.JSON         `json:"health_goals"`
    NutritionalNeeds    datatypes.JSON         `json:"nutritional_needs"`
    CreatedAt           time.Time              `json:"created_at"`
    UpdatedAt           time.Time              `json:"updated_at"`
}

type UserFeedback struct {
    ID              string         `gorm:"type:uuid;primary_key;default:gen_random_uuid()" json:"id"`
    UserID          string         `gorm:"type:uuid;not null" json:"user_id"`
    FoodID          string         `gorm:"type:uuid" json:"food_id"`
    Rating          int            `gorm:"check:rating >= 1 AND rating <= 5" json:"rating"`
    FeedbackDetails datatypes.JSON `json:"feedback_details"`
    MealType        string         `json:"meal_type"`
    CreatedAt       time.Time      `json:"created_at"`
    
    // Associations
    User User `gorm:"foreignKey:UserID" json:"user,omitempty"`
    Food Food `gorm:"foreignKey:FoodID" json:"food,omitempty"`
}
```

### Food Data Model (GORM)

```go
type Food struct {
    ID                string         `gorm:"type:uuid;primary_key;default:gen_random_uuid()" json:"id"`
    Name              string         `gorm:"not null" json:"name"`
    Category          string         `json:"category"`
    Cuisine           pq.StringArray `gorm:"type:text[]" json:"cuisine"`
    NutritionalInfo   datatypes.JSON `json:"nutritional_info"`
    Allergens         pq.StringArray `gorm:"type:text[]" json:"allergens"`
    DietaryTags       pq.StringArray `gorm:"type:text[]" json:"dietary_tags"`
    PreparationTime   int            `json:"preparation_time"`
    DifficultyLevel   string         `json:"difficulty_level"`
    ExternalRecipeIDs datatypes.JSON `json:"external_recipe_ids"`
    CreatedAt         time.Time      `json:"created_at"`
    UpdatedAt         time.Time      `json:"updated_at"`
    
    // Associations
    MealPlans []MealPlan     `gorm:"foreignKey:FoodID" json:"meal_plans,omitempty"`
    Feedback  []UserFeedback `gorm:"foreignKey:FoodID" json:"feedback,omitempty"`
}

type MealPlan struct {
    ID        string    `gorm:"type:uuid;primary_key;default:gen_random_uuid()" json:"id"`
    UserID    string    `gorm:"type:uuid;not null" json:"user_id"`
    Date      time.Time `gorm:"type:date" json:"date"`
    MealType  string    `json:"meal_type"`
    FoodID    string    `gorm:"type:uuid" json:"food_id"`
    Status    string    `gorm:"default:planned" json:"status"`
    CreatedAt time.Time `json:"created_at"`
    UpdatedAt time.Time `json:"updated_at"`
    
    // Associations
    User User `gorm:"foreignKey:UserID" json:"user,omitempty"`
    Food Food `gorm:"foreignKey:FoodID" json:"food,omitempty"`
}
```

## Error Handling

### API Error Responses

All API endpoints will return consistent error responses:

```typescript
interface ApiError {
  error: {
    code: string;
    message: string;
    details?: any;
    timestamp: string;
    requestId: string;
  };
}
```

### Error Categories

1. **Authentication Errors (401)**
   - Invalid or expired tokens
   - Missing authentication headers

2. **Authorization Errors (403)**
   - Insufficient permissions
   - Account restrictions

3. **Validation Errors (400)**
   - Invalid input data
   - Missing required fields
   - Constraint violations

4. **Resource Errors (404)**
   - User not found
   - Food item not found
   - Meal plan not found

5. **External Service Errors (502/503)**
   - Nutrition API unavailable
   - Recipe service timeout
   - Database connection issues

### Retry and Fallback Strategies

- **External API Failures**: Implement exponential backoff with circuit breaker pattern
- **Database Failures**: Use read replicas for fallback queries
- **Cache Failures**: Graceful degradation to direct database queries
- **ML Service Failures**: Fall back to rule-based recommendations

## Testing Strategy

### Unit Testing

- **Coverage Target**: 90% code coverage for all services
- **Framework**: Go testing package with testify, Flutter test framework
- **Focus Areas**: Business logic, data validation, utility functions, use cases

### Integration Testing

- **API Testing**: Test all endpoints with various input scenarios using Go HTTP test
- **Database Testing**: Test data persistence and retrieval with test containers
- **External Service Testing**: Mock external APIs for consistent testing

### End-to-End Testing

- **Mobile Testing**: Flutter integration tests and widget tests
- **Web Testing**: Playwright for Next.js browser automation
- **Cross-Platform Testing**: Ensure feature parity between platforms

### Performance Testing

- **Load Testing**: k6 for Go API load testing
- **Database Performance**: Query optimization and indexing validation
- **Mobile Performance**: Flutter performance monitoring and profiling

### Security Testing

- **Authentication Testing**: JWT token validation and expiration
- **Input Validation**: SQL injection and XSS prevention
- **Data Privacy**: Ensure PII protection and GDPR compliance

### Testing Data Management

- **Test Database**: Separate database for testing with seed data
- **Mock Services**: Mock external APIs for reliable testing
- **Test User Accounts**: Predefined test users with various profiles

## Deployment Strategy

### Mobile App Deployment

**CI/CD Pipeline with GitHub Actions (Self-hosted runners):**

```yaml
# .github/workflows/mobile-deploy.yml
name: Mobile App Deployment
on:
  push:
    branches: [main, develop]
    paths: ['mobile/**']

jobs:
  test:
    runs-on: self-hosted
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
      - run: flutter test
      - run: flutter analyze

  deploy-ios:
    needs: test
    runs-on: self-hosted
    if: github.ref == 'refs/heads/main'
    steps:
      - uses: actions/checkout@v3
      - name: Setup Fastlane
        run: bundle install
      - name: Deploy to TestFlight
        run: fastlane ios beta
        env:
          MATCH_PASSWORD: ${{ secrets.MATCH_PASSWORD }}
          FASTLANE_APPLE_APPLICATION_SPECIFIC_PASSWORD: ${{ secrets.FASTLANE_APPLE_APPLICATION_SPECIFIC_PASSWORD }}

  deploy-android:
    needs: test
    runs-on: self-hosted
    if: github.ref == 'refs/heads/main'
    steps:
      - uses: actions/checkout@v3
      - name: Setup Fastlane
        run: bundle install
      - name: Deploy to Play Store
        run: fastlane android beta
        env:
          PLAY_STORE_JSON_KEY: ${{ secrets.PLAY_STORE_JSON_KEY }}
```

**Fastlane Configuration:**

```ruby
# mobile/fastlane/Fastfile
default_platform(:ios)

platform :ios do
  desc "Deploy to TestFlight"
  lane :beta do
    setup_ci if ENV['CI']
    match(type: "appstore", readonly: true)
    build_app(
      scheme: "Runner",
      export_method: "app-store",
      output_directory: "./build/ios"
    )
    upload_to_testflight(
      skip_waiting_for_build_processing: true,
      skip_submission: true
    )
  end

  desc "Deploy to App Store"
  lane :release do
    setup_ci if ENV['CI']
    match(type: "appstore", readonly: true)
    build_app(scheme: "Runner", export_method: "app-store")
    upload_to_app_store(
      force: true,
      reject_if_possible: true,
      skip_metadata: false,
      skip_screenshots: false,
      submit_for_review: true
    )
  end
end

platform :android do
  desc "Deploy to Play Store Beta"
  lane :beta do
    build_android_app(
      task: "bundle",
      build_type: "Release",
      project_dir: "android/"
    )
    upload_to_play_store(
      track: "beta",
      aab: "build/app/outputs/bundle/release/app-release.aab"
    )
  end

  desc "Deploy to Play Store Production"
  lane :release do
    build_android_app(
      task: "bundle",
      build_type: "Release",
      project_dir: "android/"
    )
    upload_to_play_store(
      track: "production",
      aab: "build/app/outputs/bundle/release/app-release.aab"
    )
  end
end
```

### Web App Deployment

**Next.js Deployment Strategy:**
- **Staging**: Vercel preview deployments for feature branches
- **Production**: Vercel production deployment from main branch
- **Self-hosted option**: Docker containers with GitHub Actions

### Backend Deployment

**Go API Deployment:**
- **Containerization**: Docker with multi-stage builds
- **Orchestration**: Kubernetes or Docker Compose
- **Database**: PostgreSQL with automated migrations
- **Caching**: Redis cluster for high availability