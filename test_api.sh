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

echo -e "\nAPI tests completed!"