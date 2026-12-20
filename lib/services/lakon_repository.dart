import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/temple_model.dart';

class LakonRepository {
  static final LakonRepository _instance = LakonRepository._internal();
  factory LakonRepository() => _instance;
  LakonRepository._internal();

  final SupabaseClient _client = Supabase.instance.client;

  String? get currentUserId => _client.auth.currentUser?.id;

  Map<String, dynamic>? get currentAuthMetadata =>
      _client.auth.currentUser?.userMetadata;

  String? get currentUserEmail => _client.auth.currentUser?.email;

  /// Memastikan baris `profiles` tersedia untuk user Google yang baru login,
  /// lalu mengembalikan profil terbarunya.
  Future<UserProfile?> ensureAndGetUserProfile({int initialXp = 0}) async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    final meta = user.userMetadata ?? const <String, dynamic>{};
    final googleName = (meta['full_name'] ??
            meta['name'] ??
            meta['username'] ??
            user.email?.split('@').first ??
            'Penjelajah Candi')
        .toString()
        .trim();
    final googleAvatar =
        (meta['avatar_url'] ?? meta['picture'])?.toString().trim();

    try {
      final existing = await _client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (existing != null) {
        final profile = UserProfile.fromMap(existing);
        final needsName =
            profile.username == null || profile.username!.trim().isEmpty;
        final needsAvatar = googleAvatar != null && profile.avatarUrl == null;

        if (needsName || needsAvatar) {
          final updated = await _client
              .from('profiles')
              .update({
                if (needsName) 'username': googleName,
                if (needsAvatar) 'avatar_url': googleAvatar,
                'updated_at': DateTime.now().toIso8601String(),
              })
              .eq('id', user.id)
              .select()
              .maybeSingle();
          if (updated != null) {
            return UserProfile.fromMap(updated);
          }
        }
        return profile;
      }

      final inserted = await _client
          .from('profiles')
          .upsert({
            'id': user.id,
            'username': googleName,
            'avatar_url': googleAvatar,
            'xp': initialXp,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .select()
          .maybeSingle();

      if (inserted != null) {
        return UserProfile.fromMap(inserted);
      }
    } catch (e) {
      debugPrint('Error ensureAndGetUserProfile: $e');
    }

    return UserProfile(
      id: user.id,
      username: googleName,
      avatarUrl: googleAvatar,
      xp: initialXp,
    );
  }

  /// Menambahkan poin XP & poin Kuis hasil kuis ke tabel `profiles` di Supabase.
  /// Memprioritaskan RPC server-side `add_quiz_xp` agar manipulasi XP langsung ditolak.
  Future<Map<String, dynamic>?> addQuizXpToProfile(int earnedPoints) async {
    final uid = currentUserId;
    final safePoints = earnedPoints.clamp(0, 100);
    if (uid == null || safePoints <= 0) return null;

    try {
      final res = await _client.rpc(
        'add_quiz_xp',
        params: {'p_earned_points': safePoints},
      );
      if (res is Map) {
        return Map<String, dynamic>.from(res);
      }
      return null;
    } catch (e) {
      debugPrint('RPC add_quiz_xp fallback to direct update: $e');
    }

    try {
      final profile = await ensureAndGetUserProfile();
      final nextXp = (profile?.xp ?? 0) + safePoints;
      await _client.from('profiles').update({
        'xp': nextXp,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', uid);
    } catch (e) {
      debugPrint('Error addQuizXpToProfile: $e');
    }
    return null;
  }

  static bool _isAllowedAvatarValue(String value) {
    if (value.isEmpty) return true;
    if (value.length > 65000) return false;
    if (RegExp(r'^assets/[A-Za-z0-9_./-]+$').hasMatch(value)) return true;
    if (RegExp(
      r'^data:image/(png|jpeg|jpg|webp);base64,[A-Za-z0-9+/=]+$',
    ).hasMatch(value)) {
      return true;
    }
    final uri = Uri.tryParse(value);
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
  }

  /// Memperbarui nama tampilan dan/atau foto profil (`avatar_url`) ke Supabase.
  Future<bool> updateUserProfile({
    required String username,
    String? avatarUrl,
    bool clearAvatar = false,
  }) async {
    final uid = currentUserId;
    final cleanName = username
        .replaceAll(RegExp(r'[\x00-\x1F\x7F]'), '')
        .trim();
    if (uid == null || cleanName.isEmpty) return false;
    final cappedName =
        cleanName.length > 40 ? cleanName.substring(0, 40) : cleanName;

    final rawAvatar = avatarUrl?.trim() ?? '';
    final String? persistedAvatar;
    if (clearAvatar) {
      persistedAvatar = '';
    } else if (rawAvatar.isNotEmpty && _isAllowedAvatarValue(rawAvatar)) {
      persistedAvatar = rawAvatar;
    } else {
      persistedAvatar = null;
    }

    try {
      await _client.rpc(
        'update_my_profile',
        params: {
          'p_username': cappedName,
          'p_avatar_url': ?persistedAvatar,
        },
      );
      return true;
    } catch (e) {
      debugPrint('RPC update_my_profile fallback: $e');
    }

    try {
      await _client
          .from('profiles')
          .update({
            'username': cappedName,
            'avatar_url': ?persistedAvatar,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', uid);
      return true;
    } catch (e) {
      debugPrint('Error updateUserProfile: $e');
      return false;
    }
  }

  /// Check-in api harian saat user login.
  /// Login pertama kali menyalakan api (`1 Hari`); logout lalu login lagi di
  /// hari WIB yang sama tidak menambah api.
  Future<Map<String, dynamic>?> claimDailyLoginStreak() async {
    final uid = currentUserId;
    if (uid == null) return null;

    try {
      final res = await _client.rpc('claim_daily_login_streak');
      if (res is Map) {
        return Map<String, dynamic>.from(res);
      }
      if (res is List && res.isNotEmpty && res.first is Map) {
        return Map<String, dynamic>.from(res.first as Map);
      }
      return null;
    } catch (e) {
      debugPrint('RPC claim_daily_login_streak error: $e');
      return null;
    }
  }

  /// Mencatat penyelesaian Puzzle Foto Candi 4x4, streak api harian, dan poin puzzle
  /// via RPC `complete_candi_puzzle`. Mengembalikan payload hasil server atau `null`
  /// jika migrasi SQL belum dijalankan di Supabase.
  Future<Map<String, dynamic>?> completeCandiPuzzle({
    required String templeId,
    required int earnedPoints,
    required int elapsedSeconds,
    required int stars,
  }) async {
    final uid = currentUserId;
    if (uid == null) return null;

    final safePoints = earnedPoints.clamp(10, 50);
    final safeElapsed = elapsedSeconds.clamp(1, 90);
    final safeStars = stars.clamp(1, 3);

    try {
      final res = await _client.rpc(
        'complete_candi_puzzle',
        params: {
          'p_temple_id': templeId,
          'p_earned_points': safePoints,
          'p_elapsed_seconds': safeElapsed,
          'p_stars': safeStars,
        },
      );
      if (res is Map) {
        return Map<String, dynamic>.from(res);
      }
      return null;
    } catch (e) {
      debugPrint('RPC complete_candi_puzzle fallback to addQuizXpToProfile: $e');
      await addQuizXpToProfile(safePoints);
      return null;
    }
  }

  /// Mengambil daftar ID candi yang puzzle-nya sudah diselesaikan user login.
  Future<Set<String>> fetchCompletedPuzzleIds() async {
    final uid = currentUserId;
    if (uid == null) return <String>{};

    try {
      final rows = await _client
          .from('user_puzzle_progress')
          .select('temple_id')
          .eq('user_id', uid);
      return (rows as List<dynamic>)
          .map((row) => row['temple_id']?.toString() ?? '')
          .where((id) => id.isNotEmpty)
          .toSet();
    } catch (e) {
      debugPrint('Error fetchCompletedPuzzleIds: $e');
      return <String>{};
    }
  }

  /// Mencatat penyelesaian dek mini-game Memory Candi Nusantara via RPC `complete_memory_deck`.
  Future<Map<String, dynamic>?> completeMemoryDeck({
    required String deckId,
    required int earnedPoints,
  }) async {
    final uid = currentUserId;
    if (uid == null) return null;

    final safePoints = earnedPoints.clamp(15, 40);
    try {
      final res = await _client.rpc(
        'complete_memory_deck',
        params: {
          'p_deck_id': deckId,
          'p_earned_points': safePoints,
        },
      );
      if (res is Map) {
        return Map<String, dynamic>.from(res);
      }
      return null;
    } catch (e) {
      debugPrint('RPC complete_memory_deck fallback: $e');
      await addQuizXpToProfile(safePoints);
      return null;
    }
  }

  /// Mengambil daftar ID dek Memory yang sudah diselesaikan user login.
  Future<Set<String>> fetchCompletedMemoryDeckIds() async {
    final uid = currentUserId;
    if (uid == null) return <String>{};

    try {
      final rows = await _client
          .from('user_memory_progress')
          .select('deck_id')
          .eq('user_id', uid);
      return (rows as List<dynamic>)
          .map((row) => row['deck_id']?.toString() ?? '')
          .where((id) => id.isNotEmpty)
          .toSet();
    } catch (e) {
      debugPrint('Error fetchCompletedMemoryDeckIds: $e');
      return <String>{};
    }
  }

  /// Mengambil daftar peringkat 10 besar untuk Kuis, Permainan, dan Api
  /// (berfungsi untuk mode Tamu maupun akun yang sudah login).
  Future<LeaderboardSnapshot> fetchCategoryLeaderboards() async {
    List<UserProfile> parseList(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((m) => UserProfile.fromMap(Map<String, dynamic>.from(m)))
          .take(10)
          .toList();
    }

    try {
      final res = await _client.rpc('get_all_leaderboards_top10');
      if (res is Map) {
        final map = Map<String, dynamic>.from(res);
        return LeaderboardSnapshot(
          kuisTop10: parseList(map['kuis']),
          permainanTop10: parseList(map['permainan']),
          apiTop10: parseList(map['api']),
          fromRpc: true,
        );
      }
    } catch (e) {
      debugPrint('RPC get_all_leaderboards_top10 fallback: $e');
    }

    // Fallback ke query langsung jika RPC belum dijalankan di Supabase SQL Editor.
    try {
      final rows = await _client.from('profiles').select().limit(50);
      final all = (rows as List<dynamic>)
          .map((r) => UserProfile.fromMap(Map<String, dynamic>.from(r)))
          .toList();

      final hasQuizPts = all.any((p) => p.quizPoints > 0);
      final kuisList = all
          .where((p) => hasQuizPts ? p.quizPoints > 0 : p.xp > 0)
          .toList()
        ..sort((a, b) => hasQuizPts
            ? b.quizPoints.compareTo(a.quizPoints)
            : b.xp.compareTo(a.xp));

      final permainanList = all.where((p) => p.gamePoints > 0).toList()
        ..sort((a, b) => b.gamePoints.compareTo(a.gamePoints));

      final apiList = all.where((p) => p.puzzleStreak > 0).toList()
        ..sort((a, b) => b.puzzleStreak.compareTo(a.puzzleStreak));

      return LeaderboardSnapshot(
        kuisTop10: kuisList.take(10).toList(),
        permainanTop10: permainanList.take(10).toList(),
        apiTop10: apiList.take(10).toList(),
      );
    } catch (e) {
      debugPrint('Error fetchCategoryLeaderboards fallback: $e');
      return const LeaderboardSnapshot();
    }
  }

  /// Keluar dari sesi Supabase Auth dan akun Google native.
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      debugPrint('Error signOut: $e');
    }
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Abaikan jika GoogleSignIn belum diinisialisasi di sesi ini (mis. belum pernah login Google)
    }
  }

  /// Mengambil profil user saat ini (termasuk total XP)
  Future<UserProfile?> getUserProfile() async {
    final uid = currentUserId;
    if (uid == null) return null;

    try {
      final res = await _client
          .from('profiles')
          .select()
          .eq('id', uid)
          .maybeSingle();

      if (res != null) {
        return UserProfile.fromMap(res);
      }
    } catch (e) {
      debugPrint('Error fetch user profile: $e');
    }
    return null;
  }

  /// Menandai 1 bagian bacaan (`sejarah` atau `budaya`) selesai (masing-masing 50% dan +50 XP).
  Future<Map<String, dynamic>?> completeTempleSection({
    required String templeId,
    required String section,
  }) async {
    final uid = currentUserId;
    if (uid == null) return null;

    final safeSection = section == 'budaya' ? 'budaya' : 'sejarah';

    try {
      final res = await _client.rpc(
        'complete_temple_section',
        params: {
          'p_temple_id': templeId,
          'p_section': safeSection,
        },
      );
      if (res is Map) {
        return Map<String, dynamic>.from(res);
      }
      return null;
    } catch (e) {
      debugPrint('RPC complete_temple_section fallback: $e');
      await addQuizXpToProfile(50);
      return null;
    }
  }

  /// Mengambil semua baris `user_progress` milik user login saat ini.
  Future<List<UserProgressData>> fetchUserProgressRows() async {
    final uid = currentUserId;
    if (uid == null) return const [];

    try {
      final rows = await _client
          .from('user_progress')
          .select()
          .eq('user_id', uid);
      return (rows as List<dynamic>)
          .map((row) => UserProgressData.fromMap(Map<String, dynamic>.from(row)))
          .toList();
    } catch (e) {
      debugPrint('Error fetchUserProgressRows: $e');
      return const [];
    }
  }
}
