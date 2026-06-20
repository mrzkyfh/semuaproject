-- ════════════════════════════════════════════════════════════════════════
--  FLUENTA — ADMIN PANEL SCHEMA
--  Jalankan di Supabase SQL Editor. Aman dijalankan ulang (idempotent).
--  Berisi: tabel profiles (role), helper is_admin(), tabel quiz_levels &
--  quiz_questions, serta RLS untuk akses admin.
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. PROFILES (menyimpan email + role tiap user) ──────────────────────────
CREATE TABLE IF NOT EXISTS public.profiles (
  id         UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email      TEXT,
  full_name  TEXT,
  role       TEXT NOT NULL DEFAULT 'user',   -- 'user' | 'admin'
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Backfill user yang sudah ada
INSERT INTO public.profiles (id, email, full_name)
SELECT id, email, raw_user_meta_data->>'full_name'
FROM auth.users
ON CONFLICT (id) DO NOTHING;

-- Otomatis buat profil saat user baru daftar
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name)
  VALUES (NEW.id, NEW.email, NEW.raw_user_meta_data->>'full_name')
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ── 2. HELPER is_admin() ────────────────────────────────────────────────────
-- SECURITY DEFINER -> bypass RLS, jadi tidak terjadi rekursi saat dipakai di
-- policy tabel profiles itu sendiri.
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS boolean
LANGUAGE sql SECURITY DEFINER STABLE
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = auth.uid() AND role = 'admin'
  );
$$;

-- ── 3. RLS untuk profiles ───────────────────────────────────────────────────
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS profiles_select ON public.profiles;
CREATE POLICY profiles_select ON public.profiles
  FOR SELECT USING (auth.uid() = id OR public.is_admin());

DROP POLICY IF EXISTS profiles_insert_self ON public.profiles;
CREATE POLICY profiles_insert_self ON public.profiles
  FOR INSERT WITH CHECK (auth.uid() = id);

DROP POLICY IF EXISTS profiles_update_admin ON public.profiles;
CREATE POLICY profiles_update_admin ON public.profiles
  FOR UPDATE USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS profiles_delete_admin ON public.profiles;
CREATE POLICY profiles_delete_admin ON public.profiles
  FOR DELETE USING (public.is_admin());

-- ── 4. QUIZ LEVELS & QUESTIONS (pindah dari hardcoded ke DB) ────────────────
CREATE TABLE IF NOT EXISTS public.quiz_levels (
  id          SERIAL PRIMARY KEY,
  title       TEXT NOT NULL,
  description TEXT,
  category    TEXT,
  order_index INT NOT NULL DEFAULT 0,
  is_locked   BOOLEAN NOT NULL DEFAULT TRUE,
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  updated_at  TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.quiz_questions (
  id                   UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  level_id             INT NOT NULL REFERENCES public.quiz_levels(id) ON DELETE CASCADE,
  question             TEXT NOT NULL,
  options              JSONB NOT NULL DEFAULT '[]'::jsonb,  -- array of string
  correct_answer_index INT NOT NULL DEFAULT 0,
  explanation          TEXT,
  difficulty           TEXT NOT NULL DEFAULT 'medium',      -- easy | medium | hard
  order_index          INT NOT NULL DEFAULT 0,
  created_at           TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_quiz_questions_level_id
  ON public.quiz_questions(level_id);

-- Tipe soal: 'multiple_choice' (default) atau 'arrange' (susun kalimat).
ALTER TABLE public.quiz_questions
  ADD COLUMN IF NOT EXISTS type TEXT NOT NULL DEFAULT 'multiple_choice';

ALTER TABLE public.quiz_levels    ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_questions ENABLE ROW LEVEL SECURITY;

-- Semua user login boleh baca; hanya admin yang boleh tulis.
DROP POLICY IF EXISTS quiz_levels_read ON public.quiz_levels;
CREATE POLICY quiz_levels_read ON public.quiz_levels
  FOR SELECT USING (auth.role() = 'authenticated');
DROP POLICY IF EXISTS quiz_levels_write ON public.quiz_levels;
CREATE POLICY quiz_levels_write ON public.quiz_levels
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS quiz_questions_read ON public.quiz_questions;
CREATE POLICY quiz_questions_read ON public.quiz_questions
  FOR SELECT USING (auth.role() = 'authenticated');
DROP POLICY IF EXISTS quiz_questions_write ON public.quiz_questions;
CREATE POLICY quiz_questions_write ON public.quiz_questions
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());

-- ── 5. WORDS — izinkan admin menulis ────────────────────────────────────────
ALTER TABLE public.words ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS words_read ON public.words;
CREATE POLICY words_read ON public.words
  FOR SELECT USING (auth.role() = 'authenticated');
DROP POLICY IF EXISTS words_write ON public.words;
CREATE POLICY words_write ON public.words
  FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());

-- ── 6. USER_VOCABULARY — "Kata-kataku" milik tiap user ──────────────────────
-- Memastikan user hanya bisa mengelola koleksinya sendiri (dipakai layar
-- Kosakata: simpan/hapus kata). Admin boleh melihat semua untuk statistik.
ALTER TABLE public.user_vocabulary ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS user_vocab_select ON public.user_vocabulary;
CREATE POLICY user_vocab_select ON public.user_vocabulary
  FOR SELECT USING (auth.uid() = user_id OR public.is_admin());

DROP POLICY IF EXISTS user_vocab_insert ON public.user_vocabulary;
CREATE POLICY user_vocab_insert ON public.user_vocabulary
  FOR INSERT WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS user_vocab_update ON public.user_vocabulary;
CREATE POLICY user_vocab_update ON public.user_vocabulary
  FOR UPDATE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS user_vocab_delete ON public.user_vocabulary;
CREATE POLICY user_vocab_delete ON public.user_vocabulary
  FOR DELETE USING (auth.uid() = user_id);

-- ── 7. USER_PROGRESS — kolom streak freeze ──────────────────────────────────
-- "Streak freeze" menyelamatkan streak saat user bolong 1 hari (lihat
-- computeDailyProgress). Default 0; didapat otomatis tiap kelipatan 7 hari.
ALTER TABLE public.user_progress
  ADD COLUMN IF NOT EXISTS streak_freezes INTEGER NOT NULL DEFAULT 0;

-- ── 8. USER_VOCABULARY — kolom Spaced Repetition (SRS) ──────────────────────
-- Menjadwalkan review kata berdasarkan algoritma SM-2 (lihat lib/core/domain/srs.dart).
ALTER TABLE public.user_vocabulary
  ADD COLUMN IF NOT EXISTS mastery        DOUBLE PRECISION NOT NULL DEFAULT 0;
ALTER TABLE public.user_vocabulary
  ADD COLUMN IF NOT EXISTS repetitions    INTEGER NOT NULL DEFAULT 0;
ALTER TABLE public.user_vocabulary
  ADD COLUMN IF NOT EXISTS interval_days  INTEGER NOT NULL DEFAULT 0;
ALTER TABLE public.user_vocabulary
  ADD COLUMN IF NOT EXISTS ease           DOUBLE PRECISION NOT NULL DEFAULT 2.5;
ALTER TABLE public.user_vocabulary
  ADD COLUMN IF NOT EXISTS next_review_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

CREATE INDEX IF NOT EXISTS idx_user_vocab_due
  ON public.user_vocabulary(user_id, next_review_at);

-- ── 9. PROFILES — flag onboarding ───────────────────────────────────────────
-- Menandai apakah user sudah menyelesaikan onboarding + placement test.
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS onboarding_done BOOLEAN NOT NULL DEFAULT FALSE;

-- ── 10. LEADERBOARD ─────────────────────────────────────────────────────────
-- Fungsi SECURITY DEFINER agar semua user login bisa melihat papan peringkat
-- TANPA membuka akses langsung ke seluruh baris user_progress. Hanya
-- mengekspos nama, XP, dan level.
CREATE OR REPLACE FUNCTION public.get_leaderboard(limit_count INT DEFAULT 50)
RETURNS TABLE(user_id UUID, name TEXT, xp INT, level INT)
LANGUAGE sql SECURITY DEFINER STABLE
AS $$
  SELECT up.user_id,
         COALESCE(NULLIF(p.full_name, ''), split_part(p.email, '@', 1), 'Pengguna') AS name,
         up.xp,
         up.level
  FROM public.user_progress up
  LEFT JOIN public.profiles p ON p.id = up.user_id
  ORDER BY up.xp DESC, up.level DESC
  LIMIT limit_count;
$$;

GRANT EXECUTE ON FUNCTION public.get_leaderboard(INT) TO authenticated, anon;

-- ════════════════════════════════════════════════════════════════════════
--  JADIKAN AKUN KAMU ADMIN
--  Ganti email di bawah dengan email akun yang ingin jadi admin, lalu jalankan.
-- ════════════════════════════════════════════════════════════════════════
-- UPDATE public.profiles SET role = 'admin' WHERE email = 'mrzkyfh@gmail.com';
