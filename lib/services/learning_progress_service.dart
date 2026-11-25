import 'package:flutter/material.dart';

import '../models/temple_model.dart';
import 'lakon_repository.dart';

/// Metadata satu target pelajaran candi pada Paspor Candi (9 target candi).
class TempleLessonMeta {
  final String templeId;
  final String title;
  final String shortName;
  final String subtitle;
  final String region;
  final String durationLabel;
  final String thumb3dAsset;

  const TempleLessonMeta({
    required this.templeId,
    required this.title,
    required this.shortName,
    required this.subtitle,
    required this.region,
    required this.durationLabel,
    required this.thumb3dAsset,
  });
}

/// Service terpusat untuk melacak:
/// - Status Login Google vs Mode Penjelajah Tamu (Guest)
/// - Identitas profil & Paspor Candi
/// - Deteksi pembacaan materi Sejarah/Budaya pada 9 candi
/// - Poin jelajah & bonus kuis + sinkronisasi real-time ke Supabase `profiles` & `user_progress`.
class LearningProgressService extends ChangeNotifier {
  LearningProgressService._internal();

  static final LearningProgressService instance =
      LearningProgressService._internal();

  static const int totalTargets = 9;
  static const int lessonXpReward = 100;

  static const List<TempleLessonMeta> lessons = [
    TempleLessonMeta(
      templeId: 'borobudur',
      title: 'Mengenal Borobudur',
      shortName: 'Borobudur',
      subtitle: 'Borobudur · Lokasi, masa, dan arsitektur',
      region: 'Jawa Tengah',
      durationLabel: '10 menit',
      thumb3dAsset: 'assets/images/3d_thumbs/borobudur.png',
    ),
    TempleLessonMeta(
      templeId: 'mendut',
      title: 'Mengenal Candi Mendut',
      shortName: 'Candi Mendut',
      subtitle: 'Mendut · Arca Buddha dan Bodhisattwa',
      region: 'Magelang',
      durationLabel: '7 menit',
      thumb3dAsset: 'assets/images/3d_thumbs/mendut.png',
    ),
    TempleLessonMeta(
      templeId: 'pawon',
      title: 'Mengenal Candi Pawon',
      shortName: 'Candi Pawon',
      subtitle: 'Pawon · Poros spiritual dan relief Kalpataru',
      region: 'Magelang',
      durationLabel: '6 menit',
      thumb3dAsset: 'assets/images/3d_thumbs/pawon.png',
    ),
    TempleLessonMeta(
      templeId: 'gedong_songo',
      title: 'Mengenal Gedong Songo',
      shortName: 'Gedong Songo',
      subtitle: 'Gedong Songo · Sembilan candi lereng Ungaran',
      region: 'Semarang',
      durationLabel: '5 menit',
      thumb3dAsset: 'assets/images/3d_thumbs/gedong_songo.png',
    ),
    TempleLessonMeta(
      templeId: 'plaosan',
      title: 'Mengenal Candi Plaosan',
      shortName: 'Candi Plaosan',
      subtitle: 'Plaosan · Candi kembar harmoni dua dinasti',
      region: 'Klaten',
      durationLabel: '10 menit',
      thumb3dAsset: 'assets/images/3d_thumbs/plaosan.png',
    ),
    TempleLessonMeta(
      templeId: 'sewu',
      title: 'Mengenal Candi Sewu',
      shortName: 'Candi Sewu',
      subtitle: 'Sewu · Susunan mandala 249 candi',
      region: 'Klaten',
      durationLabel: '9 menit',
      thumb3dAsset: 'assets/images/3d_thumbs/sewu.png',
    ),
    TempleLessonMeta(
      templeId: 'sukuh',
      title: 'Mengenal Candi Sukuh',
      shortName: 'Candi Sukuh',
      subtitle: 'Sukuh · Piramida terpancung lereng Lawu',
      region: 'Karanganyar',
      durationLabel: '8 menit',
      thumb3dAsset: 'assets/images/3d_thumbs/sukuh.png',
    ),
    TempleLessonMeta(
      templeId: 'cetho',
      title: 'Mengenal Candi Cetho',
      shortName: 'Candi Cetho',
      subtitle: 'Cetho · Teras berundak di atas awan',
      region: 'Karanganyar',
      durationLabel: '6 menit',
      thumb3dAsset: 'assets/images/3d_thumbs/cetho.png',
    ),
    TempleLessonMeta(
      templeId: 'prambanan',
      title: 'Mengenal Candi Prambanan',
      shortName: 'Candi Prambanan',
      subtitle: 'Prambanan · Mahakarya Hindu Trimurti',
      region: 'Klaten',
      durationLabel: '10 menit',
      thumb3dAsset: 'assets/images/3d_thumbs/prambanan.png',
    ),
  ];

  bool _hasEnteredAsGuest = false;
  String _userName = 'Penjelajah Tamu';
  String _userRole = 'Penjelajah Candi';
  String? _avatarUrl;
  String _passportCode = 'TAMU01';

  int _points = 0;
  int _lastQuizPointsEarned = 0;
  bool _hasCompletedQuiz = false;

  /// Daftar profil leaderboard dari Supabase (saat user sudah login).
  List<UserProfile> _remoteLeaderboard = const [];

  final List<String> _completedTempleIds = <String>[];
  final Map<String, Set<String>> _readSections = <String, Set<String>>{};
  final Map<String, double> _readingScrollProgress = <String, double>{};

  bool _isSyncing = false;

  // --- Getters ---
  bool get isLoggedIn => LakonRepository().currentUserId != null;
  bool get hasEnteredAsGuest => _hasEnteredAsGuest;
  String? get currentUserId => LakonRepository().currentUserId;
  String? get avatarUrl => _avatarUrl;

  String get userName => _userName;
  String get userRole {
    if (isPenjagaWarisanUnlocked) return 'Penjaga Warisan';
    if (!isLoggedIn) return 'Mode Tamu · Akun belum tertaut';
    return _userRole;
  }

  String get rawUserRole => _userRole;
  String get passportCode => _passportCode;
  String get passportLabel => 'PASPOR / $_passportCode';

  int get points => _points;
  int get lastQuizPointsEarned => _lastQuizPointsEarned;
  bool get hasCompletedQuiz => _hasCompletedQuiz;
  List<UserProfile> get remoteLeaderboard => _remoteLeaderboard;

  int get completedCount => _completedTempleIds.length;
  int get remainingCount =>
      (totalTargets - completedCount).clamp(0, totalTargets);
  double get progressRatio =>
      totalTargets == 0 ? 0.0 : (completedCount / totalTargets).clamp(0.0, 1.0);
  int get progressPercent => (progressRatio * 100).round();
  bool get isPenjagaWarisanUnlocked => completedCount >= totalTargets;

  String get initials {
    final parts = _userName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'PT';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  /// Peringkat user murni dari data user nyata di tabel `profiles` Supabase.
  /// Mengembalikan `0` jika belum tertaut atau belum ada data user di peringkat.
  int get currentRank {
    if (!isLoggedIn || _remoteLeaderboard.isEmpty) return 0;
    final myUid = currentUserId;

    final sorted = List<UserProfile>.from(_remoteLeaderboard)
      ..sort((a, b) => b.xp.compareTo(a.xp));

    final idx = sorted.indexWhere((p) => p.id == myUid);
    if (idx >= 0) return idx + 1;

    int higherCount = 0;
    for (final p in sorted) {
      if (p.xp > _points) higherCount++;
    }
    return higherCount + 1;
  }

  bool isTempleCompleted(String templeId) =>
      _completedTempleIds.contains(templeId);

  Set<String> readSectionsFor(String templeId) =>
      Set.unmodifiable(_readSections[templeId] ?? const <String>{});

  double readingProgressFor(String templeId) =>
      _readingScrollProgress[templeId] ??
      (isTempleCompleted(templeId) ? 1.0 : 0.0);

  TempleLessonMeta? lessonById(String templeId) {
    for (final lesson in lessons) {
      if (lesson.templeId == templeId) return lesson;
    }
    return null;
  }

  List<TempleLessonMeta> get completedLessons {
    final result = <TempleLessonMeta>[];
    for (final id in _completedTempleIds) {
      final meta = lessonById(id);
      if (meta != null) result.add(meta);
    }
    return result;
  }

  List<TempleLessonMeta> get remainingLessons =>
      lessons.where((l) => !_completedTempleIds.contains(l.templeId)).toList();

  TempleLessonMeta? get nextRecommendedLesson {
    final remaining = remainingLessons;
    return remaining.isNotEmpty ? remaining.first : null;
  }

  List<TempleLessonMeta> get recentCompletedHighlights {
    final completed = completedLessons;
    if (completed.isEmpty) return const [];
    return completed.reversed.take(3).toList();
  }

  // --- Session & Auth Actions ---

  /// Masuk sebagai Penjelajah Tamu (Peringkat dinonaktifkan sampai akun ditautkan).
  void enterAsGuest() {
    _hasEnteredAsGuest = true;
    if (!isLoggedIn) {
      if (_userName.trim().isEmpty) {
        _userName = 'Penjelajah Tamu';
      }
      _passportCode = 'TAMU01';
    }
    notifyListeners();
  }

  /// Keluar dari akun Google dan kembali ke layar Login.
  Future<void> signOutAccount() async {
    await LakonRepository().signOut();
    _hasEnteredAsGuest = false;
    _userName = 'Penjelajah Tamu';
    _userRole = 'Penjelajah Candi';
    _avatarUrl = null;
    _passportCode = 'TAMU01';
    _points = 0;
    _lastQuizPointsEarned = 0;
    _hasCompletedQuiz = false;
    _completedTempleIds.clear();
    _readSections.clear();
    _readingScrollProgress.clear();
    _remoteLeaderboard = const [];
    notifyListeners();
  }

  /// Sinkronisasi penuh saat user berhasil Login Google (termasuk migrasi progres tamu!).
  Future<void> syncWithSupabaseIfLoggedIn() async {
    if (_isSyncing || !isLoggedIn) return;
    _isSyncing = true;
    try {
      final repo = LakonRepository();

      // Simpan daftar candi & poin lokal yang mungkin sudah didapat saat mode Tamu
      final guestCompletedSnapshot = List<String>.from(_completedTempleIds);
      final guestPointsSnapshot = _points;

      final profile = await repo.ensureAndGetUserProfile(
        initialXp: guestPointsSnapshot,
      );

      if (profile != null) {
        if (profile.username != null && profile.username!.trim().isNotEmpty) {
          _userName = profile.username!.trim();
        }
        _avatarUrl = profile.avatarUrl;
        _points = profile.xp > guestPointsSnapshot
            ? profile.xp
            : guestPointsSnapshot;
        if (profile.id.length >= 6) {
          _passportCode = profile.id.substring(0, 6).toUpperCase();
        }
      }

      // Sinkronkan candi yang sempat diselesaikan saat mode Tamu ke Supabase
      for (final guestTempleId in guestCompletedSnapshot) {
        await repo.completeTempleExploration(
          templeId: guestTempleId,
          xpReward: 0, // XP sudah dihitung di initialXp
        );
      }

      final temples = await repo.fetchAllTemplesWithProgress();
      for (final t in temples) {
        if (t.isCompleted &&
            lessonById(t.id) != null &&
            !_completedTempleIds.contains(t.id)) {
          _completedTempleIds.add(t.id);
        }
      }

      _remoteLeaderboard = await repo.fetchLeaderboardProfiles(limit: 20);
      notifyListeners();
    } catch (e) {
      debugPrint('Sync learning progress error: $e');
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> refreshLeaderboard() async {
    if (!isLoggedIn) return;
    _remoteLeaderboard =
        await LakonRepository().fetchLeaderboardProfiles(limit: 20);
    notifyListeners();
  }

  // --- Learning & Quiz Actions ---

  void updateReadingScroll(String templeId, double fraction) {
    final clamped = fraction.clamp(0.0, 1.0);
    final prev = _readingScrollProgress[templeId] ?? 0.0;
    if (clamped > prev) {
      _readingScrollProgress[templeId] = clamped;
    }
  }

  Future<bool> markTempleRead(
    String templeId, {
    required String section,
  }) async {
    if (lessonById(templeId) == null) return false;

    _readSections.putIfAbsent(templeId, () => <String>{}).add(section);
    _readingScrollProgress[templeId] = 1.0;

    final alreadyDone = _completedTempleIds.contains(templeId);
    if (alreadyDone) {
      notifyListeners();
      return false;
    }

    _completedTempleIds.add(templeId);
    _points += lessonXpReward;
    notifyListeners();

    await LakonRepository().completeTempleExploration(
      templeId: templeId,
      xpReward: lessonXpReward,
    );
    if (isLoggedIn) {
      await refreshLeaderboard();
    }
    return true;
  }

  Future<void> recordQuizReward(int earnedPoints) async {
    _hasCompletedQuiz = true;
    // Saat user belum login (mode Tamu), poin tidak bertambah setelah mengerjakan soal.
    if (!isLoggedIn) {
      _lastQuizPointsEarned = 0;
      notifyListeners();
      return;
    }

    _lastQuizPointsEarned = earnedPoints;
    _points += earnedPoints;
    notifyListeners();

    if (earnedPoints > 0) {
      await LakonRepository().addQuizXpToProfile(earnedPoints);
      await refreshLeaderboard();
    }
  }

  void updateProfile({
    required String name,
    String? role,
  }) {
    final cleanName = name.trim();
    if (cleanName.isNotEmpty) {
      _userName = cleanName;
    }
    if (role != null && role.trim().isNotEmpty) {
      _userRole = role.trim();
    }
    notifyListeners();
  }

  void resetLocalProgress() {
    _completedTempleIds.clear();
    _readSections.clear();
    _readingScrollProgress.clear();
    if (!isLoggedIn) {
      _points = 0;
    }
    _lastQuizPointsEarned = 0;
    _hasCompletedQuiz = false;
    notifyListeners();
  }

  String buildShareSummary() {
    final badgeStatus = isPenjagaWarisanUnlocked
        ? 'Penjaga Warisan (Tercapai!)'
        : 'Menuju Penjaga Warisan ($progressPercent%)';
    final rankText = currentRank > 0
        ? '(Peringkat #$currentRank)'
        : '(Belum masuk peringkat)';
    final rankLine = isLoggedIn
        ? 'Poin Jelajah: ${formatPoints(_points)} $rankText'
        : 'Poin Jelajah Lokal: ${formatPoints(_points)} (Akun belum tertaut)';
    return 'Paspor Candi LAKON · $_userName\n'
        'No. $_passportCode\n'
        '$rankLine\n'
        'Pelajaran Tuntas: $completedCount / $totalTargets candi\n'
        'Status: $badgeStatus';
  }

  static String formatPoints(int value) {
    final str = value.toString();
    final buf = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final remaining = str.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buf.write('.');
      }
      buf.write(str[i]);
    }
    return buf.toString();
  }

  static String indonesianNumberWord(int n) {
    switch (n) {
      case 0:
        return 'Nol';
      case 1:
        return 'Satu';
      case 2:
        return 'Dua';
      case 3:
        return 'Tiga';
      case 4:
        return 'Empat';
      case 5:
        return 'Lima';
      case 6:
        return 'Enam';
      case 7:
        return 'Tujuh';
      case 8:
        return 'Delapan';
      case 9:
        return 'Sembilan';
      default:
        return '$n';
    }
  }
}
