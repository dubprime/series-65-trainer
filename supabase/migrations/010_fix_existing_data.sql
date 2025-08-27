-- Fix existing data in user_progress table
-- Update records that have selected_answer but submitted=false

UPDATE user_progress 
SET 
    submitted = true,
    attempts = GREATEST(attempts, 1),
    correct_attempts = CASE 
        WHEN is_correct = true THEN GREATEST(correct_attempts, 1)
        ELSE correct_attempts
    END,
    answered_at = COALESCE(answered_at, NOW())
WHERE 
    selected_answer IS NOT NULL 
    AND selected_answer != ''
    AND submitted = false;

