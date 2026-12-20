-- ==============================================================================
-- LAKONAPP: FULL DATABASE UPDATE (9 CANDI, 50% SEJARAH / 50% BUDAYA, PUZZLE & API)
-- File: supabase/full_database_update.sql
-- Jalankan SELURUH isi file ini sekali di Supabase Dashboard -> SQL Editor -> Run
-- Aman dijalankan berulang kali (idempotent).
-- ==============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ------------------------------------------------------------------------------
-- 1. PASTIKAN 9 CANDI RESMI TERDAFTAR DI `public.temples`
--    Menggunakan DO block agar tidak bentrok dengan constraint UNIQUE(order_index)
--    jika ada baris lama (mis. `arjuna`).
-- ------------------------------------------------------------------------------
DO $$
DECLARE
    v_item RECORD;
    v_next_order INT;
BEGIN
    FOR v_item IN
        SELECT * FROM (
            VALUES
                ('borobudur', 'Candi Borobudur', 'Wangsa Syailendra • Abad 8-9 M', 'Borobudur, Magelang, Jawa Tengah', 'Monumen Buddha Mahayana terbesar di dunia dengan tiga ranah kosmologi.', 'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/borobudur.glb/model-v1.glb'),
                ('mendut', 'Candi Mendut', 'Wangsa Syailendra • Abad 9 M', 'Magelang, Jawa Tengah', 'Candi Buddha dalam satu garis lurus suci bersama Pawon dan Borobudur.', 'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/borobudur.glb/model-v1.glb'),
                ('pawon', 'Candi Pawon', 'Wangsa Syailendra • Abad 8-9 M', 'Magelang, Jawa Tengah', 'Candi persinggahan suci berhias relief Pohon Kalpataru.', 'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/borobudur.glb/model-v1.glb'),
                ('gedong_songo', 'Candi Gedong Songo', 'Wangsa Sanjaya • Abad 8-9 M', 'Kab. Semarang, Jawa Tengah', 'Gugusan sembilan candi Hindu di lereng Gunung Ungaran.', 'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/borobudur.glb/model-v1.glb'),
                ('plaosan', 'Candi Plaosan', 'Abad 9 M · Rakai Pikatan', 'Klaten, Jawa Tengah', 'Candi kembar harmoni arsitektur Buddha dan Hindu.', 'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/borobudur.glb/model-v1.glb'),
                ('sewu', 'Candi Sewu', 'Abad 8 M · Rakai Panangkaran', 'Klaten, Jawa Tengah', 'Kompleks mandala Manjusrigrha dengan 249 candi dan Dwarapala.', 'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/borobudur.glb/model-v1.glb'),
                ('sukuh', 'Candi Sukuh', 'Abad 15 M · Akhir Majapahit', 'Karanganyar, Jawa Tengah', 'Candi berprofil piramida terpotong di lereng Gunung Lawu.', 'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/borobudur.glb/model-v1.glb'),
                ('cetho', 'Candi Cetho', 'Abad 15 M · Akhir Majapahit', 'Karanganyar, Jawa Tengah', 'Candi berundak 13 teras di ketinggian lereng Lawu.', 'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/borobudur.glb/model-v1.glb'),
                ('prambanan', 'Candi Prambanan', 'Abad 9 M · Kerajaan Medang', 'Sleman–Klaten, DI Yogyakarta', 'Mahakarya candi Hindu Trimurti tertinggi di Nusantara.', 'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/borobudur.glb/model-v1.glb')
        ) AS t(id, name, era, location, short_description, model_3d_url)
    LOOP
        IF NOT EXISTS (SELECT 1 FROM public.temples WHERE id = v_item.id) THEN
            SELECT COALESCE(MAX(order_index), 0) + 1
            INTO v_next_order
            FROM public.temples;

            INSERT INTO public.temples (
                id,
                order_index,
                name,
                era,
                location,
                short_description,
                model_3d_url
            ) VALUES (
                v_item.id,
                v_next_order,
                v_item.name,
                v_item.era,
                v_item.location,
                v_item.short_description,
                v_item.model_3d_url
            );
        END IF;
    END LOOP;
END
$$;

-- ------------------------------------------------------------------------------
-- 2. TAMBAH KOLOM STREAK API & POIN PUZZLE DI `public.profiles`
-- ------------------------------------------------------------------------------
ALTER TABLE public.profiles
    ADD COLUMN IF NOT EXISTS puzzle_streak INT NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS last_puzzle_date DATE,
    ADD COLUMN IF NOT EXISTS puzzle_points INT NOT NULL DEFAULT 0;

-- ------------------------------------------------------------------------------
-- 3. TAMBAH KOLOM PEMBACAAN TERPISAH SEJARAH (50%) & BUDAYA (50%) DI `user_progress`
-- ------------------------------------------------------------------------------
ALTER TABLE public.user_progress
    ADD COLUMN IF NOT EXISTS sejarah_read BOOLEAN NOT NULL DEFAULT false,
    ADD COLUMN IF NOT EXISTS budaya_read BOOLEAN NOT NULL DEFAULT false;

-- Backfill baris lama yang sudah is_completed = true agar tetap 100%
UPDATE public.user_progress
SET sejarah_read = true,
    budaya_read = true,
    current_progress = 100
WHERE is_completed = true
  AND sejarah_read = false
  AND budaya_read = false;

-- ------------------------------------------------------------------------------
-- 4. TABEL PROGRESS PUZZLE FOTO CANDI (`public.user_puzzle_progress`) + RLS
-- ------------------------------------------------------------------------------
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

-- ------------------------------------------------------------------------------
-- 5. ANTI-TAMPERING TRIGGER PADA `public.profiles`
-- ------------------------------------------------------------------------------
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

-- ------------------------------------------------------------------------------
-- 6. RPC BARU: TUNTASKAN 1 BAGIAN BACAAN (SEJARAH 50% ATAU BUDAYA 50%)
--    - Membaca sejarah saja  -> current_progress = 50,  +50 XP
--    - Membaca budaya saja   -> current_progress = 50,  +50 XP
--    - Membaca keduanya      -> current_progress = 100, is_completed = true (+50 XP kedua)
-- ------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.complete_temple_section(
    p_temple_id TEXT,
    p_section TEXT
)
RETURNS JSONB AS $$
DECLARE
    v_user_id UUID;
    v_section_xp CONSTANT INT := 50;
    v_old_sejarah BOOLEAN := false;
    v_old_budaya BOOLEAN := false;
    v_next_sejarah BOOLEAN := false;
    v_next_budaya BOOLEAN := false;
    v_already_read BOOLEAN := false;
    v_progress INT := 0;
    v_is_completed BOOLEAN := false;
    v_added_xp INT := 0;
    v_new_xp INT := 0;
BEGIN
    v_user_id := auth.uid();
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Pengguna belum login';
    END IF;

    IF p_section NOT IN ('sejarah', 'budaya') THEN
        RAISE EXCEPTION 'Bagian bacaan harus sejarah atau budaya';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM public.temples WHERE id = p_temple_id) THEN
        RAISE EXCEPTION 'ID candi tidak valid';
    END IF;

    SELECT sejarah_read, budaya_read
    INTO v_old_sejarah, v_old_budaya
    FROM public.user_progress
    WHERE user_id = v_user_id AND temple_id = p_temple_id;

    v_old_sejarah := COALESCE(v_old_sejarah, false);
    v_old_budaya := COALESCE(v_old_budaya, false);

    v_already_read := CASE
        WHEN p_section = 'sejarah' THEN v_old_sejarah
        ELSE v_old_budaya
    END;

    v_next_sejarah := v_old_sejarah OR (p_section = 'sejarah');
    v_next_budaya := v_old_budaya OR (p_section = 'budaya');
    v_progress := (CASE WHEN v_next_sejarah THEN 50 ELSE 0 END)
                + (CASE WHEN v_next_budaya THEN 50 ELSE 0 END);
    v_is_completed := v_next_sejarah AND v_next_budaya;

    INSERT INTO public.user_progress (
        user_id,
        temple_id,
        sejarah_read,
        budaya_read,
        current_progress,
        is_completed,
        completed_at,
        updated_at
    )
    VALUES (
        v_user_id,
        p_temple_id,
        v_next_sejarah,
        v_next_budaya,
        v_progress,
        v_is_completed,
        CASE WHEN v_is_completed THEN now() ELSE NULL END,
        now()
    )
    ON CONFLICT (user_id, temple_id)
    DO UPDATE SET
        sejarah_read = public.user_progress.sejarah_read OR EXCLUDED.sejarah_read,
        budaya_read = public.user_progress.budaya_read OR EXCLUDED.budaya_read,
        current_progress = (
            CASE WHEN (public.user_progress.sejarah_read OR EXCLUDED.sejarah_read) THEN 50 ELSE 0 END
            + CASE WHEN (public.user_progress.budaya_read OR EXCLUDED.budaya_read) THEN 50 ELSE 0 END
        ),
        is_completed = (
            (public.user_progress.sejarah_read OR EXCLUDED.sejarah_read)
            AND (public.user_progress.budaya_read OR EXCLUDED.budaya_read)
        ),
        completed_at = CASE
            WHEN (
                (public.user_progress.sejarah_read OR EXCLUDED.sejarah_read)
                AND (public.user_progress.budaya_read OR EXCLUDED.budaya_read)
            ) THEN COALESCE(public.user_progress.completed_at, now())
            ELSE NULL
        END,
        updated_at = now();

    IF NOT v_already_read THEN
        v_added_xp := v_section_xp;
        PERFORM set_config('lakon.allow_xp_update', 'true', true);
        UPDATE public.profiles
        SET xp = xp + v_section_xp,
            updated_at = now()
        WHERE id = v_user_id
        RETURNING xp INTO v_new_xp;
    ELSE
        SELECT xp INTO v_new_xp FROM public.profiles WHERE id = v_user_id;
    END IF;

    RETURN jsonb_build_object(
        'success', true,
        'temple_id', p_temple_id,
        'section', p_section,
        'sejarah_read', v_next_sejarah,
        'budaya_read', v_next_budaya,
        'current_progress', v_progress,
        'is_completed', v_is_completed,
        'already_read', v_already_read,
        'added_xp', v_added_xp,
        'total_xp', COALESCE(v_new_xp, 0)
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- ------------------------------------------------------------------------------
-- 7. AMANKAN `complete_temple_exploration` (KOMPATIBILITAS PENUH)
-- ------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.complete_temple_exploration(
    p_temple_id TEXT,
    p_xp_reward INT DEFAULT 100
)
RETURNS JSONB AS $$
DECLARE
    v_user_id UUID;
    v_new_xp INT;
    v_already_completed BOOLEAN := false;
    v_fixed_xp CONSTANT INT := 100;
BEGIN
    v_user_id := auth.uid();
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Pengguna belum terotentikasi';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM public.temples WHERE id = p_temple_id) THEN
        RAISE EXCEPTION 'ID candi tidak valid';
    END IF;

    SELECT is_completed INTO v_already_completed
    FROM public.user_progress
    WHERE user_id = v_user_id AND temple_id = p_temple_id;

    INSERT INTO public.user_progress (
        user_id,
        temple_id,
        sejarah_read,
        budaya_read,
        current_progress,
        is_completed,
        completed_at,
        updated_at
    )
    VALUES (v_user_id, p_temple_id, true, true, 100, true, now(), now())
    ON CONFLICT (user_id, temple_id)
    DO UPDATE SET
        sejarah_read = true,
        budaya_read = true,
        is_completed = true,
        current_progress = 100,
        completed_at = COALESCE(public.user_progress.completed_at, now()),
        updated_at = now();

    IF v_already_completed IS NOT TRUE THEN
        PERFORM set_config('lakon.allow_xp_update', 'true', true);
        UPDATE public.profiles
        SET xp = xp + v_fixed_xp,
            updated_at = now()
        WHERE id = v_user_id
        RETURNING xp INTO v_new_xp;
    ELSE
        SELECT xp INTO v_new_xp FROM public.profiles WHERE id = v_user_id;
    END IF;

    RETURN jsonb_build_object(
        'success', true,
        'temple_id', p_temple_id,
        'already_completed', COALESCE(v_already_completed, false),
        'added_xp', CASE WHEN v_already_completed IS TRUE THEN 0 ELSE v_fixed_xp END,
        'total_xp', COALESCE(v_new_xp, 0)
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- ------------------------------------------------------------------------------
-- 8. RPC XP KUIS (`add_quiz_xp`)
-- ------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.add_quiz_xp(
    p_earned_points INT
)
RETURNS JSONB AS $$
DECLARE
    v_user_id UUID;
    v_new_xp INT;
    v_last_update TIMESTAMPTZ;
BEGIN
    v_user_id := auth.uid();
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Pengguna belum terotentikasi';
    END IF;

    IF p_earned_points IS NULL OR p_earned_points < 1 OR p_earned_points > 100 THEN
        RAISE EXCEPTION 'Nilai poin kuis tidak valid (harus 1..100)';
    END IF;

    SELECT updated_at INTO v_last_update
    FROM public.profiles
    WHERE id = v_user_id;

    IF v_last_update IS NOT NULL AND (now() - v_last_update) < interval '20 seconds' THEN
        RAISE EXCEPTION 'Permintaan poin terlalu cepat, silakan coba lagi sebentar lagi';
    END IF;

    PERFORM set_config('lakon.allow_xp_update', 'true', true);
    UPDATE public.profiles
    SET xp = xp + p_earned_points,
        updated_at = now()
    WHERE id = v_user_id
    RETURNING xp INTO v_new_xp;

    RETURN jsonb_build_object(
        'success', true,
        'added_xp', p_earned_points,
        'total_xp', COALESCE(v_new_xp, 0)
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- ------------------------------------------------------------------------------
-- 9. RPC PUZZLE FOTO CANDI 4x4 & STREAK API WIB (`complete_candi_puzzle`)
-- ------------------------------------------------------------------------------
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

    IF NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = v_user_id) THEN
        RAISE EXCEPTION 'Profil pengguna tidak ditemukan';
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
        updated_at = now()
    WHERE id = v_user_id
    RETURNING xp, puzzle_points INTO v_new_xp, v_new_puzzle_points;

    RETURN jsonb_build_object(
        'success', true,
        'temple_id', p_temple_id,
        'already_rewarded', v_already_rewarded,
        'added_points', v_added_points,
        'total_xp', v_new_xp,
        'puzzle_points', v_new_puzzle_points
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- ------------------------------------------------------------------------------
-- 10. RLS READ-ONLY UNTUK TABEL `kuis` (JIKA SUDAH ADA)
-- ------------------------------------------------------------------------------
DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM information_schema.tables
        WHERE table_schema = 'public' AND table_name = 'kuis'
    ) THEN
        EXECUTE 'ALTER TABLE public.kuis ENABLE ROW LEVEL SECURITY';
        EXECUTE 'DROP POLICY IF EXISTS "Allow public read access on kuis" ON public.kuis';
        EXECUTE 'CREATE POLICY "Allow public read access on kuis" ON public.kuis FOR SELECT TO anon, authenticated USING (true)';
    END IF;
END
$$;

-- ------------------------------------------------------------------------------
-- 11. RPC CHECK-IN API HARIAN SAAT LOGIN (`claim_daily_login_streak`)
--     - Login pertama kali -> api otomatis jadi 1
--     - Logout lalu login ulang di hari yang sama (WIB) -> TIDAK bertambah
--     - Login di hari berikutnya -> api +1
--     - Bolos > 1 hari -> reset ke 1
-- ------------------------------------------------------------------------------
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

    -- Pastikan baris profiles selalu tersedia untuk user yang baru login
    INSERT INTO public.profiles (id, username, xp, puzzle_streak, puzzle_points)
    VALUES (v_user_id, 'Penjelajah Candi', 0, 0, 0)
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

GRANT EXECUTE ON FUNCTION public.claim_daily_login_streak() TO authenticated;

-- Paksa Supabase PostgREST memuat ulang skema & RPC terbaru
NOTIFY pgrst, 'reload schema';
