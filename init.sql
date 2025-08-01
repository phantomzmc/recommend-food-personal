-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create database if it doesn't exist
SELECT 'CREATE DATABASE personalized_food'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'personalized_food');