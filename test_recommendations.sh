#!/bin/bash

# Test script for food recommendation API

BASE_URL="http://localhost:8080/api/v1"
TEST_USER_ID="550e8400-e29b-41d4-a716-446655440001"

echo "🧪 Testing Food Recommendation API"
echo "=================================="

# Test health endpoint
echo "1. Testing health endpoint..."
curl -s "$BASE_URL/../health" | jq '.'
echo ""

# Test get all foods
echo "2. Testing get all foods..."
curl -s "$BASE_URL/foods" | jq '.count'
echo ""

# Test breakfast recommendations
echo "3. Testing breakfast recommendations..."
curl -s "$BASE_URL/foods/recommendations?user_id=$TEST_USER_ID&meal_type=breakfast&count=3" | jq '.recommendations | length'
echo ""

# Test lunch recommendations
echo "4. Testing lunch recommendations..."
curl -s "$BASE_URL/foods/recommendations?user_id=$TEST_USER_ID&meal_type=lunch&count=3" | jq '.recommendations | length'
echo ""

# Test dinner recommendations
echo "5. Testing dinner recommendations..."
curl -s "$BASE_URL/foods/recommendations?user_id=$TEST_USER_ID&meal_type=dinner&count=3" | jq '.recommendations | length'
echo ""

# Test snack recommendations
echo "6. Testing snack recommendations..."
curl -s "$BASE_URL/foods/recommendations?user_id=$TEST_USER_ID&meal_type=snack&count=3" | jq '.recommendations | length'
echo ""

# Test food search
echo "7. Testing food search..."
curl -s "$BASE_URL/foods/search?q=chicken" | jq '.foods | length'
echo ""

# Test detailed breakfast recommendation
echo "8. Testing detailed breakfast recommendation..."
curl -s "$BASE_URL/foods/recommendations?user_id=$TEST_USER_ID&meal_type=breakfast&count=1" | jq '.recommendations[0] | {food_name: .food.name, confidence: .confidence, reasoning: .reasoning}'
echo ""

echo "✅ API tests completed!"