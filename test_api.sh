#!/bin/bash

echo "Testing Personalized Food API..."

# Test health endpoint
echo "1. Testing health endpoint:"
curl -s -X GET http://localhost:8080/health | jq .

# Test user registration
echo -e "\n2. Testing user registration:"
curl -s -X POST http://localhost:8080/api/v1/users/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123"}' | jq .

# Test getting all foods
echo -e "\n3. Testing get all foods:"
curl -s -X GET http://localhost:8080/api/v1/foods/ | jq .

# Test food search
echo -e "\n4. Testing food search:"
curl -s -X GET "http://localhost:8080/api/v1/foods/search?q=chicken" | jq .

# Test food recommendations
echo -e "\n5. Testing food recommendations:"
curl -s -X GET "http://localhost:8080/api/v1/foods/recommendations?user_id=550e8400-e29b-41d4-a716-446655440001&meal_type=breakfast&count=3" | jq .

# Test feedback submission
echo -e "\n6. Testing feedback submission:"
curl -s -X POST http://localhost:8080/api/v1/foods/feedback \
  -H "Content-Type: application/json" \
  -d '{"user_id":"550e8400-e29b-41d4-a716-446655440001","food_id":"550e8400-e29b-41d4-a716-446655440003","rating":5,"comment":"Great recommendation!","meal_type":"breakfast"}' | jq .

echo -e "\nAPI tests completed!"