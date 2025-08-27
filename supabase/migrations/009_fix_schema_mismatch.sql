-- Fix schema mismatch between local and production
-- Ensure user_progress table has the correct columns

-- Add missing columns if they don't exist
ALTER TABLE user_progress 
ADD COLUMN IF NOT EXISTS attempts INTEGER DEFAULT 0;

ALTER TABLE user_progress 
ADD COLUMN IF NOT EXISTS correct_attempts INTEGER DEFAULT 0;

ALTER TABLE user_progress 
ADD COLUMN IF NOT EXISTS answered_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();

-- Remove old column if it exists (rename to new standard)
DO $$ 
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_progress' AND column_name = 'last_attempted_at'
    ) THEN
        -- Copy data from old column to new column if answered_at is null
        UPDATE user_progress 
        SET answered_at = last_attempted_at 
        WHERE answered_at IS NULL AND last_attempted_at IS NOT NULL;
        
        -- Drop the old column
        ALTER TABLE user_progress DROP COLUMN last_attempted_at;
    END IF;
END $$;

