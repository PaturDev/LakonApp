-- ==============================================================================
-- LAKONAPP: SECURITY HARDENING (ANTI-TAMPERING XP & RLS PROTECTIONS)
-- Jalankan isi file ini sekali di Supabase Dashboard -> SQL Editor
-- ==============================================================================

-- 1. Proteksi kolom `xp` di tabel `profiles`:
-- Blokir segala manipulasi kolom `xp` secara langsung lewat REST API (INSERT maupun UPDATE)
-- kecuali jika dijalankan dari RPC `SECURITY DEFINER` tepercaya di bawah ini.
CREATE OR REPLACE FUNCTION public.protect_profile_xp()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF current_setting('lakon.allow_xp_update', true) IS DISTINCT FROM 'true' THEN
            NEW.xp := 0;
        END IF;
        RETURN NEW;
    END IF;

    IF NEW.xp IS DISTINCT FROM OLD.xp THEN
        IF current_setting('lakon.allow_xp_update', true) IS DISTINCT FROM 'true' THEN
            RAISE EXCEPTION 'Modifikasi XP secara langsung tidak diizinkan';
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

DROP TRIGGER IF EXISTS trg_protect_profile_xp ON public.profiles;
CREATE TRIGGER trg_protect_profile_xp
    BEFORE INSERT OR UPDATE ON public.profiles
    FOR EACH ROW EXECUTE FUNCTION public.protect_profile_xp();

-- 2. Amankan `complete_temple_exploration`:
-- Memvalidasi `p_temple_id` di tabel `temples`, mengabaikan nilai XP dari client
-- (selalu menggunakan konstanta server 100 XP), dan hanya memberi XP 1x per candi.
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
        current_progress,
        is_completed,
        completed_at,
        updated_at
    )
    VALUES (v_user_id, p_temple_id, 100, true, now(), now())
    ON CONFLICT (user_id, temple_id)
    DO UPDATE SET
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
        'already_completed', v_already_completed,
        'added_xp', CASE WHEN v_already_completed THEN 0 ELSE v_fixed_xp END,
        'total_xp', v_new_xp
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- 3. RPC aman untuk penambahan XP hasil kuis:
-- Membatasi rentang 1..100 XP dan menerapkan jeda minimal 20 detik antar klaim kuis.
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
        'total_xp', v_new_xp
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- 4. Kunci tabel `kuis` (jika ada) agar hanya bisa dibaca (Read-Only) oleh user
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
