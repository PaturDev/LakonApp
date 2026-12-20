-- ==============================================================================
-- LAKONAPP: PERINGKAT 3 KATEGORI (KUIS, PERMAINAN, API) - TOP 10 & AKSES TAMU
-- File: supabase/leaderboard_3categories_migration.sql
-- Jalankan SELURUH isi file ini di Supabase Dashboard -> SQL Editor -> Run
-- Aman dijalankan berulang kali (idempotent).
-- ==============================================================================

-- 1. Tambah kolom `quiz_points` dan `memory_points` pada `public.profiles`
ALTER TABLE public.profiles
    ADD COLUMN IF NOT EXISTS quiz_points INT NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS memory_points INT NOT NULL DEFAULT 0;

-- 2. Tabel progress penyelesaian Mini-Game Memory Candi Nusantara per user
CREATE TABLE IF NOT EXISTS public.user_memory_progress (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    deck_id VARCHAR(64) NOT NULL CHECK (
        deck_id IN ('borobudur_story', 'prambanan_ramayana')
    ),
    points_earned INT NOT NULL DEFAULT 0,
    completed_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    CONSTRAINT user_memory_unique UNIQUE (user_id, deck_id)
);

CREATE INDEX IF NOT EXISTS idx_user_memory_progress_user
    ON public.user_memory_progress(user_id);

ALTER TABLE public.user_memory_progress ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow users to view own memory progress" ON public.user_memory_progress;
CREATE POLICY "Allow users to view own memory progress"
    ON public.user_memory_progress FOR SELECT
    TO authenticated
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Allow users to insert own memory progress" ON public.user_memory_progress;
CREATE POLICY "Allow users to insert own memory progress"
    ON public.user_memory_progress FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Allow users to update own memory progress" ON public.user_memory_progress;
CREATE POLICY "Allow users to update own memory progress"
    ON public.user_memory_progress FOR UPDATE
    TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- 3. Perbarui trigger anti-tampering pada `public.profiles`
CREATE OR REPLACE FUNCTION public.protect_profile_xp()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF current_setting('lakon.allow_xp_update', true) IS DISTINCT FROM 'true' THEN
            NEW.xp := 0;
            NEW.quiz_points := 0;
            NEW.memory_points := 0;
            NEW.puzzle_points := 0;
            NEW.puzzle_streak := 0;
            NEW.last_puzzle_date := NULL;
        END IF;
        RETURN NEW;
    END IF;

    IF (
        NEW.xp IS DISTINCT FROM OLD.xp
        OR NEW.quiz_points IS DISTINCT FROM OLD.quiz_points
        OR NEW.memory_points IS DISTINCT FROM OLD.memory_points
        OR NEW.puzzle_points IS DISTINCT FROM OLD.puzzle_points
        OR NEW.puzzle_streak IS DISTINCT FROM OLD.puzzle_streak
        OR NEW.last_puzzle_date IS DISTINCT FROM OLD.last_puzzle_date
    ) THEN
        IF current_setting('lakon.allow_xp_update', true) IS DISTINCT FROM 'true' THEN
            RAISE EXCEPTION 'Modifikasi XP, poin, atau api secara langsung tidak diizinkan';
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

DROP TRIGGER IF EXISTS trg_protect_profile_xp ON public.profiles;
CREATE TRIGGER trg_protect_profile_xp
    BEFORE INSERT OR UPDATE ON public.profiles
    FOR EACH ROW EXECUTE FUNCTION public.protect_profile_xp();

-- 4. Perbarui RPC `add_quiz_xp` agar juga mencatat `quiz_points` secara terpisah
CREATE OR REPLACE FUNCTION public.add_quiz_xp(
    p_earned_points INT
)
RETURNS JSONB AS $$
DECLARE
    v_user_id UUID;
    v_new_xp INT;
    v_new_quiz_points INT;
BEGIN
    v_user_id := auth.uid();
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Pengguna belum terotentikasi';
    END IF;

    IF p_earned_points IS NULL OR p_earned_points < 1 OR p_earned_points > 100 THEN
        RAISE EXCEPTION 'Nilai poin kuis tidak valid (harus 1..100)';
    END IF;

    PERFORM set_config('lakon.allow_xp_update', 'true', true);
    UPDATE public.profiles
    SET xp = xp + p_earned_points,
        quiz_points = quiz_points + p_earned_points,
        updated_at = now()
    WHERE id = v_user_id
    RETURNING xp, quiz_points INTO v_new_xp, v_new_quiz_points;

    RETURN jsonb_build_object(
        'success', true,
        'added_xp', p_earned_points,
        'total_xp', COALESCE(v_new_xp, 0),
        'quiz_points', COALESCE(v_new_quiz_points, 0)
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- 5. RPC baru untuk mencatat penyelesaian & poin Memory Candi Nusantara
CREATE OR REPLACE FUNCTION public.complete_memory_deck(
    p_deck_id TEXT,
    p_earned_points INT
)
RETURNS JSONB AS $$
DECLARE
    v_user_id UUID;
    v_safe_points INT;
    v_already_rewarded BOOLEAN := false;
    v_added_points INT := 0;
    v_new_xp INT := 0;
    v_new_memory_points INT := 0;
    v_new_puzzle_points INT := 0;
BEGIN
    v_user_id := auth.uid();
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Pengguna belum login';
    END IF;

    IF p_deck_id NOT IN ('lanskap_candi', 'siluet_3d', 'borobudur_story', 'prambanan_ramayana') THEN
        RAISE EXCEPTION 'ID dek memory tidak valid';
    END IF;

    v_safe_points := LEAST(GREATEST(COALESCE(p_earned_points, 15), 15), 40);

    SELECT EXISTS (
        SELECT 1
        FROM public.user_memory_progress
        WHERE user_id = v_user_id
          AND deck_id = p_deck_id
          AND points_earned > 0
    ) INTO v_already_rewarded;

    v_added_points := CASE WHEN v_already_rewarded THEN 0 ELSE v_safe_points END;

    INSERT INTO public.user_memory_progress (
        user_id,
        deck_id,
        points_earned,
        completed_at,
        updated_at
    )
    VALUES (
        v_user_id,
        p_deck_id,
        v_safe_points,
        now(),
        now()
    )
    ON CONFLICT (user_id, deck_id)
    DO UPDATE SET
        points_earned = GREATEST(public.user_memory_progress.points_earned, EXCLUDED.points_earned),
        updated_at = now();

    PERFORM set_config('lakon.allow_xp_update', 'true', true);
    UPDATE public.profiles
    SET xp = xp + v_added_points,
        memory_points = memory_points + v_added_points,
        updated_at = now()
    WHERE id = v_user_id
    RETURNING xp, memory_points, puzzle_points
    INTO v_new_xp, v_new_memory_points, v_new_puzzle_points;

    RETURN jsonb_build_object(
        'success', true,
        'deck_id', p_deck_id,
        'already_rewarded', v_already_rewarded,
        'added_points', v_added_points,
        'total_xp', COALESCE(v_new_xp, 0),
        'memory_points', COALESCE(v_new_memory_points, 0),
        'puzzle_points', COALESCE(v_new_puzzle_points, 0)
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- 6. Pastikan `claim_daily_login_streak` juga menginisialisasi kolom baru
CREATE OR REPLACE FUNCTION public.claim_daily_login_streak()
RETURNS JSONB AS $$
DECLARE
    v_user_id UUID;
    v_today DATE;
    v_old_streak INT := 0;
    v_last_date DATE;
    v_new_streak INT := 1;
BEGIN
    v_user_id := auth.uid();
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Pengguna belum login';
    END IF;

    PERFORM set_config('lakon.allow_xp_update', 'true', true);
    v_today := (now() AT TIME ZONE 'Asia/Jakarta')::date;

    INSERT INTO public.profiles (id, username, xp, quiz_points, memory_points, puzzle_streak, puzzle_points)
    VALUES (v_user_id, 'Penjelajah Candi', 0, 0, 0, 0, 0)
    ON CONFLICT (id) DO NOTHING;

    SELECT puzzle_streak, last_puzzle_date
    INTO v_old_streak, v_last_date
    FROM public.profiles
    WHERE id = v_user_id
    FOR UPDATE;

    IF v_last_date = v_today AND COALESCE(v_old_streak, 0) >= 1 THEN
        RETURN jsonb_build_object(
            'success', true,
            'incremented', false,
            'puzzle_streak', v_old_streak,
            'last_puzzle_date', v_today
        );
    ELSIF v_last_date = (v_today - 1) THEN
        v_new_streak := COALESCE(v_old_streak, 0) + 1;
    ELSE
        v_new_streak := 1;
    END IF;

    UPDATE public.profiles
    SET puzzle_streak = v_new_streak,
        last_puzzle_date = v_today,
        updated_at = now()
    WHERE id = v_user_id;

    RETURN jsonb_build_object(
        'success', true,
        'incremented', true,
        'puzzle_streak', v_new_streak,
        'last_puzzle_date', v_today
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- 7. RPC PUBLIK (TAMU & LOGIN): Ambil 10 Besar Peringkat Kuis, Permainan, dan Api
--    Hanya mengembalikan data aman (id, nama, avatar, poin, streak) tanpa data sensitif.
--    Tamu bisa MELIHAT peringkat, namun tetap tidak bisa masuk ke peringkat tanpa login.
CREATE OR REPLACE FUNCTION public.get_all_leaderboards_top10()
RETURNS JSONB AS $$
DECLARE
    v_kuis JSONB;
    v_permainan JSONB;
    v_api JSONB;
BEGIN
    SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::jsonb)
    INTO v_kuis
    FROM (
        SELECT
            id,
            username,
            avatar_url,
            xp,
            quiz_points,
            puzzle_points,
            memory_points,
            puzzle_streak
        FROM public.profiles
        WHERE COALESCE(quiz_points, 0) > 0
        ORDER BY quiz_points DESC, xp DESC, updated_at ASC
        LIMIT 10
    ) t;

    SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::jsonb)
    INTO v_permainan
    FROM (
        SELECT
            id,
            username,
            avatar_url,
            xp,
            quiz_points,
            puzzle_points,
            memory_points,
            puzzle_streak
        FROM public.profiles
        WHERE (COALESCE(puzzle_points, 0) + COALESCE(memory_points, 0)) > 0
        ORDER BY (COALESCE(puzzle_points, 0) + COALESCE(memory_points, 0)) DESC,
                 puzzle_points DESC,
                 xp DESC,
                 updated_at ASC
        LIMIT 10
    ) t;

    SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::jsonb)
    INTO v_api
    FROM (
        SELECT
            id,
            username,
            avatar_url,
            xp,
            quiz_points,
            puzzle_points,
            memory_points,
            puzzle_streak
        FROM public.profiles
        WHERE COALESCE(puzzle_streak, 0) > 0
        ORDER BY puzzle_streak DESC, xp DESC, updated_at ASC
        LIMIT 10
    ) t;

    RETURN jsonb_build_object(
        'kuis', v_kuis,
        'permainan', v_permainan,
        'api', v_api
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- 8. RPC untuk mengubah nama penjelajah & foto profil agar langsung terbaca di Podium/Peringkat
CREATE OR REPLACE FUNCTION public.update_my_profile(
    p_username TEXT,
    p_avatar_url TEXT DEFAULT NULL
)
RETURNS JSONB AS $$
DECLARE
    v_user_id UUID;
    v_clean_name TEXT;
    v_clean_avatar TEXT;
BEGIN
    v_user_id := auth.uid();
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Pengguna belum login';
    END IF;

    v_clean_name := left(btrim(regexp_replace(COALESCE(p_username, ''), '[[:cntrl:]]', '', 'g')), 40);
    IF length(v_clean_name) = 0 THEN
        RAISE EXCEPTION 'Nama tidak boleh kosong';
    END IF;

    IF p_avatar_url IS NOT NULL THEN
        v_clean_avatar := btrim(p_avatar_url);
        IF v_clean_avatar <> '' THEN
            IF length(v_clean_avatar) > 65000 THEN
                RAISE EXCEPTION 'Ukuran foto profil terlalu besar';
            END IF;
            IF NOT (
                v_clean_avatar ~ '^assets/[A-Za-z0-9_./-]+$'
                OR v_clean_avatar ~ '^https?://[^\s<>"]+$'
                OR v_clean_avatar ~ '^data:image/(png|jpeg|jpg|webp);base64,[A-Za-z0-9+/=]+$'
            ) THEN
                RAISE EXCEPTION 'Format foto profil tidak diizinkan';
            END IF;
        END IF;
    ELSE
        v_clean_avatar := NULL;
    END IF;

    UPDATE public.profiles
    SET username = v_clean_name,
        avatar_url = CASE
            WHEN v_clean_avatar IS NULL THEN avatar_url
            ELSE v_clean_avatar
        END,
        updated_at = now()
    WHERE id = v_user_id;

    RETURN jsonb_build_object(
        'success', true,
        'username', v_clean_name,
        'avatar_url', v_clean_avatar
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

GRANT EXECUTE ON FUNCTION public.add_quiz_xp(INT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.complete_memory_deck(TEXT, INT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.claim_daily_login_streak() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_all_leaderboards_top10() TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.update_my_profile(TEXT, TEXT) TO authenticated;

-- Muat ulang cache skema PostgREST
NOTIFY pgrst, 'reload schema';
