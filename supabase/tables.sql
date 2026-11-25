-- ==============================================================================
-- LAKONAPP: TABLES & ROW LEVEL SECURITY (RLS) POLICIES
-- File: supabase/tables.sql
-- ==============================================================================

-- 1. Enable pgcrypto for UUID generation if needed
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. TABEL: temples
CREATE TABLE IF NOT EXISTS public.temples (
    id VARCHAR(64) PRIMARY KEY,
    order_index INT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    era TEXT,
    location TEXT,
    short_description TEXT,
    hero_image_url TEXT,
    audio_duration TEXT,
    model_3d_url TEXT,
    detail_sections JSONB NOT NULL DEFAULT '[]'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- 3. TABEL: missions
CREATE TABLE IF NOT EXISTS public.missions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    temple_id VARCHAR(64) NOT NULL REFERENCES public.temples(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT,
    target_count INT NOT NULL DEFAULT 1,
    xp_reward INT NOT NULL DEFAULT 100,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- 4. TABEL: profiles
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    username TEXT,
    avatar_url TEXT,
    xp INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- 5. TABEL: user_progress
CREATE TABLE IF NOT EXISTS public.user_progress (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    temple_id VARCHAR(64) NOT NULL REFERENCES public.temples(id) ON DELETE CASCADE,
    current_progress INT NOT NULL DEFAULT 0,
    is_completed BOOLEAN NOT NULL DEFAULT false,
    completed_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    CONSTRAINT user_temple_progress_unique UNIQUE (user_id, temple_id)
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_temples_order ON public.temples(order_index);
CREATE INDEX IF NOT EXISTS idx_missions_temple_id ON public.missions(temple_id);
CREATE INDEX IF NOT EXISTS idx_user_progress_user ON public.user_progress(user_id);
CREATE INDEX IF NOT EXISTS idx_user_progress_completed ON public.user_progress(user_id, is_completed);

-- ==============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ==============================================================================

-- Enable RLS on all tables
ALTER TABLE public.temples ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.missions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_progress ENABLE ROW LEVEL SECURITY;

-- 1. Policies for 'temples' (Public Read-Only)
CREATE POLICY "Allow public read access on temples"
    ON public.temples FOR SELECT
    TO anon, authenticated
    USING (true);

-- 2. Policies for 'missions' (Public Read-Only)
CREATE POLICY "Allow public read access on missions"
    ON public.missions FOR SELECT
    TO anon, authenticated
    USING (true);

-- 3. Policies for 'profiles'
CREATE POLICY "Allow users to view own or public profiles"
    ON public.profiles FOR SELECT
    TO anon, authenticated
    USING (true);

CREATE POLICY "Allow users to update own profile"
    ON public.profiles FOR UPDATE
    TO authenticated
    USING (auth.uid() = id)
    WITH CHECK (auth.uid() = id);

CREATE POLICY "Allow users to insert own profile"
    ON public.profiles FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = id);

-- 4. Policies for 'user_progress'
CREATE POLICY "Allow users to view own progress"
    ON public.user_progress FOR SELECT
    TO authenticated
    USING (auth.uid() = user_id);

CREATE POLICY "Allow users to insert own progress"
    ON public.user_progress FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Allow users to update own progress"
    ON public.user_progress FOR UPDATE
    TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- ==============================================================================
-- AUTOMATIC PROFILE CREATION TRIGGER
-- ==============================================================================
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, username, avatar_url, xp)
    VALUES (
        NEW.id,
        COALESCE(
            NEW.raw_user_meta_data->>'full_name',
            NEW.raw_user_meta_data->>'name',
            NEW.raw_user_meta_data->>'username',
            split_part(NEW.email, '@', 1)
        ),
        COALESCE(
            NEW.raw_user_meta_data->>'avatar_url',
            NEW.raw_user_meta_data->>'picture'
        ),
        0
    )
    ON CONFLICT (id) DO UPDATE SET
        username = COALESCE(public.profiles.username, EXCLUDED.username),
        avatar_url = COALESCE(public.profiles.avatar_url, EXCLUDED.avatar_url);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ==============================================================================
-- STORED PROCEDURE: ATOMIC COMPLETE TEMPLE EXPLORATION
-- Menandai selesai baca, menambah XP, dan menyiapkan transisi candi berikutnya
-- ==============================================================================
CREATE OR REPLACE FUNCTION public.complete_temple_exploration(
    p_temple_id TEXT,
    p_xp_reward INT DEFAULT 100
)
RETURNS JSONB AS $$
DECLARE
    v_user_id UUID;
    v_new_xp INT;
    v_already_completed BOOLEAN := false;
BEGIN
    v_user_id := auth.uid();
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Pengguna belum terotentikasi';
    END IF;

    -- Periksa apakah sudah diselesaikan sebelumnya
    SELECT is_completed INTO v_already_completed
    FROM public.user_progress
    WHERE user_id = v_user_id AND temple_id = p_temple_id;

    -- Update atau Insert user progress
    INSERT INTO public.user_progress (user_id, temple_id, current_progress, is_completed, completed_at, updated_at)
    VALUES (v_user_id, p_temple_id, 100, true, now(), now())
    ON CONFLICT (user_id, temple_id)
    DO UPDATE SET
        is_completed = true,
        current_progress = 100,
        completed_at = COALESCE(public.user_progress.completed_at, now()),
        updated_at = now();

    -- Tambahkan XP ke profile jika baru pertama kali menyelesaikan
    IF v_already_completed IS NOT TRUE THEN
        UPDATE public.profiles
        SET xp = xp + p_xp_reward,
            updated_at = now()
        WHERE id = v_user_id
        RETURNING xp INTO v_new_xp;
    ELSE
        SELECT xp INTO v_new_xp FROM public.profiles WHERE id = v_user_id;
    END IF;

    RETURN jsonb_build_object(
        'success', true,
        'temple_id', p_temple_id,
        'already_completed', v_already_completed,
        'added_xp', CASE WHEN v_already_completed THEN 0 ELSE p_xp_reward END,
        'total_xp', v_new_xp
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
