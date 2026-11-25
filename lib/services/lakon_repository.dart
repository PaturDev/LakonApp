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
        final needsXpBoost = initialXp > profile.xp;

        if (needsName || needsXpBoost) {
          final updated = await _client
              .from('profiles')
              .update({
                if (needsName) 'username': googleName,
                if (googleAvatar != null && profile.avatarUrl == null)
                  'avatar_url': googleAvatar,
                if (needsXpBoost) 'xp': initialXp,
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

  /// Menambahkan poin XP hasil kuis ke tabel `profiles` di Supabase.
  /// Memprioritaskan RPC server-side `add_quiz_xp` agar manipulasi XP langsung ditolak.
  Future<void> addQuizXpToProfile(int earnedPoints) async {
    final uid = currentUserId;
    final safePoints = earnedPoints.clamp(0, 100);
    if (uid == null || safePoints <= 0) return;

    try {
      await _client.rpc(
        'add_quiz_xp',
        params: {'p_earned_points': safePoints},
      );
      return;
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
  }

  /// Mengambil daftar peringkat teratas dari tabel `profiles` di Supabase.
  Future<List<UserProfile>> fetchLeaderboardProfiles({int limit = 20}) async {
    try {
      final rows = await _client
          .from('profiles')
          .select()
          .order('xp', ascending: false)
          .limit(limit);
      return (rows as List<dynamic>)
          .map((r) => UserProfile.fromMap(Map<String, dynamic>.from(r)))
          .toList();
    } catch (e) {
      debugPrint('Error fetchLeaderboardProfiles: $e');
      return const [];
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

  // Fallback 9 candi jika offline / tabel Supabase belum terisi lengkap
  static final List<Map<String, dynamic>> defaultTemplesRaw = [
    {
      'id': 'borobudur',
      'order_index': 1,
      'name': 'Candi Borobudur',
      'era': 'Wangsa Syailendra • Abad 8-9 M',
      'location': 'Borobudur, Magelang',
      'short_description':
          'Monumen Buddha Mahayana terbesar di dunia. Struktur kosmologi berundak dari Kamadhatu, Rupadhatu, hingga Arupadhatu.',
      'hero_image_url':
          'https://images.unsplash.com/photo-1596402184320-417e7178b2cd?q=80&w=1200&auto=format&fit=crop',
      'audio_duration': '14 mnt audio',
      'model_3d_url':
          'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/borobudur.glb/model-v1.glb',
    },
    {
      'id': 'mendut',
      'order_index': 2,
      'name': 'Candi Mendut',
      'era': 'Wangsa Syailendra • Tahun 824 M',
      'location': 'Magelang • 3 km ke Borobudur',
      'short_description':
          'Titik awal ziarah trilogi suci bersama Borobudur. Menampung arca agung Dhyani Buddha Cakyamuni (Vairocana) setinggi 3 meter.',
      'hero_image_url':
          'https://images.unsplash.com/photo-1608889175123-8ee362201f81?q=80&w=1200&auto=format&fit=crop',
      'audio_duration': '8 mnt audio',
      'model_3d_url':
          'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/borobudur.glb/model-v1.glb',
    },
    {
      'id': 'pawon',
      'order_index': 3,
      'name': 'Candi Pawon (Brajanalan)',
      'era': 'Trilogi Poros Spiritual • Abad 8 M',
      'location': 'Poros Tengah Magelang',
      'short_description':
          'Pusat transit peziarahan suci antara Mendut dan Borobudur. Menampilkan relief pohon Kalpataru pemenuh harapan.',
      'hero_image_url':
          'https://images.unsplash.com/photo-1590076215667-875d4ef2d7ee?q=80&w=1200&auto=format&fit=crop',
      'audio_duration': '7 mnt audio',
      'model_3d_url':
          'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/borobudur.glb/model-v1.glb',
    },
    {
      'id': 'gedong_songo',
      'order_index': 4,
      'name': 'Candi Gedong Songo',
      'era': 'Wangsa Sanjaya • Abad 8-9 M',
      'location': 'Gunung Ungaran, Semarang',
      'short_description':
          'Sembilan gugusan candi pemujaan Siwa di lereng volkanik sejuk 1.200 mdpl yang berdampingan dengan hembusan kawah geotermal.',
      'hero_image_url':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/a/a2/Candi_Gedong_Songo_III.jpg/1280px-Candi_Gedong_Songo_III.jpg',
      'audio_duration': '9 mnt audio',
      'model_3d_url':
          'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/borobudur.glb/model-v1.glb',
    },
    {
      'id': 'plaosan',
      'order_index': 5,
      'name': 'Candi Plaosan (Lor & Kidul)',
      'era': 'Pramodhawardhani & Rakai Pikatan • Abad 9 M',
      'location': 'Prambanan, Klaten',
      'short_description':
          'Candi kembar lambang cinta toleransi penyatuan dinasti Sailendra (Buddha) dan Sanjaya (Hindu).',
      'hero_image_url':
          'https://images.unsplash.com/photo-1591871937573-74dbba515c4c?q=80&w=1200&auto=format&fit=crop',
      'audio_duration': '11 mnt audio',
      'model_3d_url':
          'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/borobudur.glb/model-v1.glb',
    },
    {
      'id': 'sewu',
      'order_index': 6,
      'name': 'Candi Sewu (Manjusrigrha)',
      'era': 'Prasasti Kelurak 782 M • Abad 8 M',
      'location': 'Kompleks Prambanan, Klaten',
      'short_description':
          'Kompleks kuil Buddha terbesar kedua di Indonesia dengan 249 perwara dan sepasang arca raksasa Dwarapala.',
      'hero_image_url':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e0/Candi_Sewu_front.jpg/1280px-Candi_Sewu_front.jpg',
      'audio_duration': '12 mnt audio',
      'model_3d_url':
          'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/borobudur.glb/model-v1.glb',
    },
    {
      'id': 'sukuh',
      'order_index': 7,
      'name': 'Candi Sukuh',
      'era': 'Akhir Kerajaan Majapahit • Abad 15 M',
      'location': '910 mdpl • Karanganyar',
      'short_description':
          'Struktur piramida terpancung trapesium unik yang sarat makna ruwatan pelepasan kutukan Kidung Sudamala.',
      'hero_image_url':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/b/b5/Candi_Sukuh_pyramid.jpg/1280px-Candi_Sukuh_pyramid.jpg',
      'audio_duration': '10 mnt audio',
      'model_3d_url':
          'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/borobudur.glb/model-v1.glb',
    },
    {
      'id': 'cetho',
      'order_index': 8,
      'name': 'Candi Cetho',
      'era': '13 Teras Berundak • 1475 M',
      'location': '1.496 mdpl • Lereng Lawu',
      'short_description':
          'Istana peribadatan arwah leluhur di atas awan dengan 13 teras berundak dan gerbang candi bentar megah.',
      'hero_image_url':
          'https://images.unsplash.com/photo-1591871937573-74dbba515c4c?q=80&w=800&auto=format&fit=crop',
      'audio_duration': '12 mnt audio',
      'model_3d_url':
          'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/borobudur.glb/model-v1.glb',
    },
    {
      'id': 'arjuna',
      'order_index': 9,
      'name': 'Kompleks Candi Arjuna',
      'era': 'Kerajaan Kalingga / Mataram Kuno • Abad 7-8 M',
      'location': '2.000 mdpl • Dataran Tinggi Dieng',
      'short_description':
          'Kompleks candi Hindu tertua di Jawa yang terletak di dataran tinggi berkabut Di-hyang (Tempat Tinggal Para Dewa).',
      'hero_image_url':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/d/d3/Candi_Arjuna_Dieng.jpg/1280px-Candi_Arjuna_Dieng.jpg',
      'audio_duration': '10 mnt audio',
      'model_3d_url':
          'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/borobudur.glb/model-v1.glb',
    },
  ];

  // In-memory progress tracking for guest mode fallback
  final Map<String, bool> _localCompletedMap = {};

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

  /// Menyelesaikan pembacaan sejarah candi:
  /// 1. Update is_completed = true di user_progress
  /// 2. Tambah XP di profile
  /// 3. Membuka candi berikutnya
  Future<bool> completeTempleExploration({
    required String templeId,
    int xpReward = 100,
  }) async {
    _localCompletedMap[templeId] = true;
    final uid = currentUserId;

    if (uid == null) {
      debugPrint('Guest user completed temple: $templeId');
      return true;
    }

    try {
      // Panggil RPC Supabase jika ada
      final res = await _client.rpc('complete_temple_exploration', params: {
        'p_temple_id': templeId,
        'p_xp_reward': xpReward,
      });
      debugPrint('RPC complete_temple_exploration success: $res');
      return true;
    } catch (e) {
      debugPrint('RPC error, fallback to direct query: $e');

      try {
        await _client.from('user_progress').upsert({
          'user_id': uid,
          'temple_id': templeId,
          'current_progress': 100,
          'is_completed': true,
          'completed_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        }, onConflict: 'user_id,temple_id');

        final profile = await getUserProfile();
        if (profile != null) {
          await _client.from('profiles').update({
            'xp': profile.xp + xpReward,
            'updated_at': DateTime.now().toIso8601String(),
          }).eq('id', uid);
        }
        return true;
      } catch (innerError) {
        debugPrint('Direct table update error: $innerError');
      }
    }
    return true;
  }

  /// Mengambil semua daftar 9 candi dengan status Lock / Unlock secara sekuensial
  Future<List<Temple>> fetchAllTemplesWithProgress() async {
    List<Map<String, dynamic>> rows = [];

    try {
      final templeRows = await _client
          .from('temples')
          .select()
          .order('order_index', ascending: true);

      if (templeRows.isNotEmpty) {
        rows = List<Map<String, dynamic>>.from(templeRows);
      }
    } catch (e) {
      debugPrint('Error fetch temples from supabase: $e');
    }

    // Jika di supabase kurang dari 9 candi, gabungkan dengan defaultTemplesRaw
    if (rows.length < defaultTemplesRaw.length) {
      final existingIds = rows.map((r) => r['id'].toString()).toSet();
      for (final def in defaultTemplesRaw) {
        if (!existingIds.contains(def['id'])) {
          rows.add(def);
        }
      }
      rows.sort((a, b) => (a['order_index'] as int).compareTo(b['order_index'] as int));
    }

    final uid = currentUserId;
    Map<String, UserProgressData> progressMap = {};

    if (uid != null) {
      try {
        final progressRows = await _client
            .from('user_progress')
            .select()
            .eq('user_id', uid);

        for (final row in progressRows) {
          final prog = UserProgressData.fromMap(row);
          progressMap[prog.templeId] = prog;
        }
      } catch (e) {
        debugPrint('Error fetch user progress: $e');
      }
    }

    List<Temple> result = [];
    bool previousCompleted = true; // Candi pertama (order_index 1) selalu terbuka

    for (int i = 0; i < rows.length; i++) {
      final row = rows[i];
      final tId = row['id'].toString();
      final prog = progressMap[tId];

      final isCompleted = (prog?.isCompleted == true) || (_localCompletedMap[tId] == true);
      final isLocked = !previousCompleted;

      result.add(Temple.fromMap(
        row,
        isCompleted: isCompleted,
        isLocked: isLocked,
        progress: prog?.currentProgress ?? (isCompleted ? 100 : 0),
      ));

      // Candi berikutnya hanya terbuka jika candi saat ini sudah selesai
      previousCompleted = isCompleted;
    }

    return result;
  }
}
