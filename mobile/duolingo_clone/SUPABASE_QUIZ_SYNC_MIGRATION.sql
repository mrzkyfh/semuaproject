-- Fluenta quiz sync migration
-- Run this in Supabase SQL Editor for an existing project.

ALTER TABLE quiz_results
  ADD COLUMN IF NOT EXISTS total_questions INTEGER DEFAULT 0,
  ADD COLUMN IF NOT EXISTS correct_answers INTEGER DEFAULT 0,
  ADD COLUMN IF NOT EXISTS xp_earned INTEGER DEFAULT 0;

ALTER TABLE user_progress
  ADD COLUMN IF NOT EXISTS total_words_learned INTEGER DEFAULT 0,
  ADD COLUMN IF NOT EXISTS daily_goal_xp INTEGER DEFAULT 1000,
  ADD COLUMN IF NOT EXISTS current_daily_xp INTEGER DEFAULT 0,
  ADD COLUMN IF NOT EXISTS streak_days INTEGER DEFAULT 0,
  ADD COLUMN IF NOT EXISTS last_activity_date TIMESTAMPTZ;

ALTER TABLE quiz_level_progress
  ADD COLUMN IF NOT EXISTS completed BOOLEAN DEFAULT FALSE;

CREATE INDEX IF NOT EXISTS idx_quiz_level_progress_user_level
  ON quiz_level_progress(user_id, level_id);

CREATE INDEX IF NOT EXISTS idx_quiz_results_user_level
  ON quiz_results(user_id, level_id);
