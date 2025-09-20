-- Migration script to add username column to existing auth_users table
-- Run this if you already have an existing CareLink database

-- Add username column to auth_users table
ALTER TABLE auth_users ADD COLUMN IF NOT EXISTS username VARCHAR(50) UNIQUE;

-- Create index for username
CREATE INDEX IF NOT EXISTS idx_auth_users_username ON auth_users(username);

-- Update existing users with placeholder usernames (optional)
-- Note: You may want to generate unique usernames for existing users
-- UPDATE auth_users SET username = CONCAT('user_', id) WHERE username IS NULL;

PRINT 'Username column added successfully to auth_users table!';
PRINT 'Note: Existing users will have NULL usernames until they update their profiles.';