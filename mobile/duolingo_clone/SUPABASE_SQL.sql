-- Setup Lengkap Database Fluenta - Supabase
-- Jalankan semua query ini di SQL Editor

-- ── HELPER FUNCTION ──────────────────────────────────────────
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ── TABLE: words ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS words (
  id          BIGSERIAL PRIMARY KEY,
  word        TEXT NOT NULL UNIQUE,
  translation TEXT NOT NULL,
  description TEXT,
  image_url   TEXT,
  audio_url   TEXT,
  category    TEXT,
  difficulty  INTEGER DEFAULT 1,
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  updated_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ── TABLE: quizzes ───────────────────────────────────────────
CREATE TABLE IF NOT EXISTS quizzes (
  id          BIGSERIAL PRIMARY KEY,
  title       TEXT NOT NULL,
  description TEXT,
  level       INTEGER NOT NULL,
  category    TEXT,
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  updated_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ── TABLE: quiz_results ──────────────────────────────────────
CREATE TABLE IF NOT EXISTS quiz_results (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id     UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  quiz_id     BIGINT REFERENCES quizzes(id) ON DELETE CASCADE,
  score       INTEGER,
  level_id    INTEGER,
  total_questions INTEGER DEFAULT 0,
  correct_answers INTEGER DEFAULT 0,
  stars       INTEGER DEFAULT 0,
  xp_earned   INTEGER DEFAULT 0,
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  updated_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ── TABLE: user_progress ─────────────────────────────────────
CREATE TABLE IF NOT EXISTS user_progress (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id     UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  total_words INTEGER DEFAULT 0,
  streak      INTEGER DEFAULT 0,
  level       INTEGER DEFAULT 1,
  xp          INTEGER DEFAULT 0,
  total_words_learned INTEGER DEFAULT 0,
  daily_goal_xp INTEGER DEFAULT 1000,
  current_daily_xp INTEGER DEFAULT 0,
  streak_days INTEGER DEFAULT 0,
  last_activity_date TIMESTAMPTZ,
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  updated_at  TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id)
);

-- ── TABLE: user_vocabulary ───────────────────────────────────
CREATE TABLE IF NOT EXISTS user_vocabulary (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id     UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  word_id     BIGINT REFERENCES words(id) ON DELETE CASCADE,
  is_learned  BOOLEAN DEFAULT FALSE,
  attempts    INTEGER DEFAULT 0,
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  updated_at  TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, word_id)
);

-- ── TABLE: quiz_level_progress ───────────────────────────────
CREATE TABLE IF NOT EXISTS quiz_level_progress (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id     UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  level_id    INTEGER NOT NULL,
  stars       INTEGER DEFAULT 0,
  completed   BOOLEAN DEFAULT FALSE,
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  updated_at  TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, level_id)
);

-- Existing-project migrations. Safe to run multiple times.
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

-- ── TABLE: chat_history ──────────────────────────────────────
CREATE TABLE IF NOT EXISTS chat_history (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id     UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  message     TEXT NOT NULL,
  response    TEXT,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ── TRIGGERS ─────────────────────────────────────────────────
CREATE TRIGGER trg_words_updated_at
  BEFORE UPDATE ON words
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_quizzes_updated_at
  BEFORE UPDATE ON quizzes
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_quiz_results_updated_at
  BEFORE UPDATE ON quiz_results
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_user_progress_updated_at
  BEFORE UPDATE ON user_progress
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_user_vocabulary_updated_at
  BEFORE UPDATE ON user_vocabulary
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_quiz_level_progress_updated_at
  BEFORE UPDATE ON quiz_level_progress
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- ── INDEXES ──────────────────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_quiz_results_user_id ON quiz_results(user_id);
CREATE INDEX IF NOT EXISTS idx_user_progress_user_id ON user_progress(user_id);
CREATE INDEX IF NOT EXISTS idx_user_vocabulary_user_id ON user_vocabulary(user_id);
CREATE INDEX IF NOT EXISTS idx_quiz_level_progress_user_id ON quiz_level_progress(user_id);
CREATE INDEX IF NOT EXISTS idx_chat_history_user_id ON chat_history(user_id);

-- ── ROW LEVEL SECURITY ───────────────────────────────────────
ALTER TABLE words DISABLE ROW LEVEL SECURITY;
ALTER TABLE quizzes DISABLE ROW LEVEL SECURITY;
ALTER TABLE quiz_results ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_vocabulary ENABLE ROW LEVEL SECURITY;
ALTER TABLE quiz_level_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE chat_history ENABLE ROW LEVEL SECURITY;

-- ── POLICIES ─────────────────────────────────────────────────
-- Quiz Results
CREATE POLICY "quiz_results_select" ON quiz_results FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "quiz_results_insert" ON quiz_results FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "quiz_results_update" ON quiz_results FOR UPDATE USING (auth.uid() = user_id);

-- User Progress
CREATE POLICY "user_progress_select" ON user_progress FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "user_progress_insert" ON user_progress FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "user_progress_update" ON user_progress FOR UPDATE USING (auth.uid() = user_id);

-- User Vocabulary
CREATE POLICY "user_vocabulary_select" ON user_vocabulary FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "user_vocabulary_insert" ON user_vocabulary FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "user_vocabulary_update" ON user_vocabulary FOR UPDATE USING (auth.uid() = user_id);

-- Quiz Level Progress
CREATE POLICY "quiz_level_select" ON quiz_level_progress FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "quiz_level_insert" ON quiz_level_progress FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "quiz_level_update" ON quiz_level_progress FOR UPDATE USING (auth.uid() = user_id);

-- Chat History
CREATE POLICY "chat_history_select" ON chat_history FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "chat_history_insert" ON chat_history FOR INSERT WITH CHECK (auth.uid() = user_id);
