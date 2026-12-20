-- ==============================================================================
-- LAKONAPP: MIGRASI DATABASE STREAK API & POIN PUZZLE CANDI
-- File: supabase/puzzle_streak_migration.sql
-- Jalankan isi file ini sekali di Supabase Dashboard -> SQL Editor
-- ==============================================================================

-- 1. Tambah kolom statistik puzzle & api harian pada tabel `public.profiles`
ALTER TABLE public.profiles
    ADD COLUMN IF NOT EXISTS puzzle_streak INT NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS last_puzzle_date DATE,
    ADD COLUMN IF NOT EXISTS puzzle_points INT NOT NULL DEFAULT 0;

-- 2. Tabel progress penyelesaian Puzzle Foto Candi per user (1 baris per candi)
CREATE TABLE IF NOT EXISTS public.user_puzzle_progress (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    temple_id VARCHAR(64) NOT NULL CHECK (
        temple_id IN (
            'borobudur',
            'prambanan',
            'mendut',
            'pawon',
            'gedong_songo',
            'plaosan',
            'sewu',
            'sukuh',
            'cetho'
        )
    ),
    best_time_seconds INT NOT NULL DEFAULT 90,
    best_stars INT NOT NULL DEFAULT 1,
    points_earned INT NOT NULL DEFAULT 0,
    completed_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    CONSTRAINT user_puzzle_unique UNIQUE (user_id, temple_id)
);

CREATE INDEX IF NOT EXISTS idx_user_puzzle_progress_user
    ON public.user_puzzle_progress(user_id);

-- 3. Row Level Security (RLS) untuk `public.user_puzzle_progress`
ALTER TABLE public.user_puzzle_progress ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow users to view own puzzle progress" ON public.user_puzzle_progress;
CREATE POLICY "Allow users to view own puzzle progress"
    ON public.user_puzzle_progress FOR SELECT
    TO authenticated
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Allow users to insert own puzzle progress" ON public.user_puzzle_progress;
CREATE POLICY "Allow users to insert own puzzle progress"
    ON public.user_puzzle_progress FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Allow users to update own puzzle progress" ON public.user_puzzle_progress;
CREATE POLICY "Allow users to update own puzzle progress"
    ON public.user_puzzle_progress FOR UPDATE
    TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- 4. Perketat trigger `protect_profile_xp` agar kolom `puzzle_streak`,
-- `last_puzzle_date`, dan `puzzle_points` juga terlindungi dari edit langsung via REST API.
CREATE OR REPLACE FUNCTION public.protect_profile_xp()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF current_setting('lakon.allow_xp_update', true) IS DISTINCT FROM 'true' THEN
            NEW.xp := 0;
            NEW.puzzle_streak := 0;
            NEW.last_puzzle_date := NULL;
            NEW.puzzle_points := 0;
        END IF;
        RETURN NEW;
    END IF;

    IF (
        NEW.xp IS DISTINCT FROM OLD.xp
        OR NEW.puzzle_streak IS DISTINCT FROM OLD.puzzle_streak
        OR NEW.last_puzzle_date IS DISTINCT FROM OLD.last_puzzle_date
        OR NEW.puzzle_points IS DISTINCT FROM OLD.puzzle_points
    ) THEN
        IF current_setting('lakon.allow_xp_update', true) IS DISTINCT FROM 'true' THEN
            RAISE EXCEPTION 'Modifikasi XP, poin puzzle, atau api secara langsung tidak diizinkan';
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

DROP TRIGGER IF EXISTS trg_protect_profile_xp ON public.profiles;
CREATE TRIGGER trg_protect_profile_xp
    BEFORE INSERT OR UPDATE ON public.profiles
    FOR EACH ROW EXECUTE FUNCTION public.protect_profile_xp();

-- 5. RPC atomik untuk mencatat penyelesaian Puzzle 4x4, menghitung Streak Api WIB,
-- serta menambahkan Poin Puzzle & total XP (hanya jika user sudah login).
CREATE OR REPLACE FUNCTION public.complete_candi_puzzle(
    p_temple_id TEXT,
    p_earned_points INT,
    p_elapsed_seconds INT DEFAULT 90,
    p_stars INT DEFAULT 1
)
RETURNS JSONB AS $$
DECLARE
    v_user_id UUID;
    v_safe_points INT;
    v_safe_stars INT;
    v_safe_elapsed INT;
    v_today DATE;
    v_old_streak INT := 0;
    v_last_date DATE;
    v_new_streak INT := 1;
    v_already_rewarded BOOLEAN := false;
    v_added_points INT := 0;
    v_new_xp INT := 0;
    v_new_puzzle_points INT := 0;
BEGIN
    v_user_id := auth.uid();
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Pengguna belum login';
    END IF;

    IF p_temple_id NOT IN (
        'borobudur',
        'prambanan',
        'mendut',
        'pawon',
        'gedong_songo',
        'plaosan',
        'sewu',
        'sukuh',
        'cetho'
    ) THEN
        RAISE EXCEPTION 'ID candi puzzle tidak valid';
    END IF;

    v_safe_points := LEAST(GREATEST(COALESCE(p_earned_points, 20), 10), 50);
    v_safe_stars := LEAST(GREATEST(COALESCE(p_stars, 1), 1), 3);
    v_safe_elapsed := LEAST(GREATEST(COALESCE(p_elapsed_seconds, 90), 1), 90);
    v_today := (now() AT TIME ZONE 'Asia/Jakarta')::date;

    SELECT puzzle_streak, last_puzzle_date
    INTO v_old_streak, v_last_date
    FROM public.profiles
    WHERE id = v_user_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Profil pengguna tidak ditemukan';
    END IF;

    IF v_last_date IS NULL THEN
        v_new_streak := 1;
    ELSIF v_last_date = v_today THEN
        v_new_streak := GREATEST(COALESCE(v_old_streak, 1), 1);
    ELSIF v_last_date = (v_today - 1) THEN
        v_new_streak := COALESCE(v_old_streak, 0) + 1;
    ELSE
        v_new_streak := 1;
    END IF;

    SELECT EXISTS (
        SELECT 1
        FROM public.user_puzzle_progress
        WHERE user_id = v_user_id
          AND temple_id = p_temple_id
          AND points_earned > 0
    ) INTO v_already_rewarded;

    v_added_points := CASE WHEN v_already_rewarded THEN 0 ELSE v_safe_points END;

    INSERT INTO public.user_puzzle_progress (
        user_id,
        temple_id,
        best_time_seconds,
        best_stars,
        points_earned,
        completed_at,
        updated_at
    )
    VALUES (
        v_user_id,
        p_temple_id,
        v_safe_elapsed,
        v_safe_stars,
        v_safe_points,
        now(),
        now()
    )
    ON CONFLICT (user_id, temple_id)
    DO UPDATE SET
        best_time_seconds = LEAST(public.user_puzzle_progress.best_time_seconds, EXCLUDED.best_time_seconds),
        best_stars = GREATEST(public.user_puzzle_progress.best_stars, EXCLUDED.best_stars),
        points_earned = GREATEST(public.user_puzzle_progress.points_earned, EXCLUDED.points_earned),
        updated_at = now();

    PERFORM set_config('lakon.allow_xp_update', 'true', true);
    UPDATE public.profiles
    SET xp = xp + v_added_points,
        puzzle_points = puzzle_points + v_added_points,
        puzzle_streak = v_new_streak,
        last_puzzle_date = v_today,
        updated_at = now()
    WHERE id = v_user_id
    RETURNING xp, puzzle_points INTO v_new_xp, v_new_puzzle_points;

    RETURN jsonb_build_object(
        'success', true,
        'temple_id', p_temple_id,
        'already_rewarded', v_already_rewarded,
        'added_points', v_added_points,
        'total_xp', v_new_xp,
        'puzzle_points', v_new_puzzle_points,
        'puzzle_streak', v_new_streak,
        'last_puzzle_date', v_today
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;
