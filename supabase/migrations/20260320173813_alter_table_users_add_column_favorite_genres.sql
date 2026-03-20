-- Add favorite_genres column to users table
ALTER TABLE users ADD COLUMN IF NOT EXISTS favorite_genres text;
