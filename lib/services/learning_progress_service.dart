import 'package:flutter/material.dart';

import '../models/temple_model.dart';
import 'lakon_repository.dart';
import 'tour_storage.dart';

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
  static const int sectionXpReward = 50;
  static const int lessonXpReward = 100;
  static const int totalSectionTargets = totalTargets * 2;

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

  /// Daftar profil leaderboard 3 kategori dari Supabase.
  List<UserProfile> _leaderboardKuis = const [];
  List<UserProfile> _leaderboardPermainan = const [];
  List<UserProfile> _leaderboardApi = const [];
  bool _leaderboardLoading = false;

  final List<String> _completedTempleIds = <String>[];
  final Map<String, Set<String>> _readSections = <String, Set<String>>{};
  final Map<String, double> _readingScrollProgress = <String, double>{};

  final Set<String> _completedPuzzleIds = <String>{};
  final Set<String> _rewardedPuzzleIds = <String>{};
  final Set<String> _completedMemoryDeckIds = <String>{};
  final Set<String> _rewardedMemoryDeckIds = <String>{};
  final Set<String> _activeLoginDates = <String>{};
  String? _loadedGameScopeKey;
  int _quizPoints = 0;
  int _puzzlePoints = 0;
  int _memoryPoints = 0;
  int _dailyPuzzleStreak = 0;
  DateTime? _lastPuzzleCompletedDate;

  bool _isSyncing = false;
  bool _pendingResync = false;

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

  String get passportCode => _passportCode;
  String get passportLabel => 'PASPOR / $_passportCode';

  int get points => _points;
  int get quizPoints => isLoggedIn ? _quizPoints : 0;
  int get puzzlePoints => isLoggedIn ? _puzzlePoints : 0;
  int get memoryPoints => isLoggedIn ? _memoryPoints : 0;
  int get totalGamePoints => puzzlePoints + memoryPoints;
  int get lastQuizPointsEarned => _lastQuizPointsEarned;
  bool get hasCompletedQuiz => _hasCompletedQuiz;
  List<UserProfile> get leaderboardKuis => _leaderboardKuis;
  List<UserProfile> get leaderboardPermainan => _leaderboardPermainan;
  List<UserProfile> get leaderboardApi => _leaderboardApi;
  bool get isLeaderboardLoading => _leaderboardLoading;

  bool get isStreakFlameLit => isLoggedIn;

  int get dailyPuzzleStreak => isLoggedIn ? _dailyPuzzleStreak : 0;

  bool isPuzzleCompleted(String templeId) =>
      _completedPuzzleIds.contains(templeId);
  bool isPuzzleRewarded(String templeId) =>
      isLoggedIn && _rewardedPuzzleIds.contains(templeId);
  bool isMemoryDeckCompleted(String deckId) =>
      _completedMemoryDeckIds.contains(deckId);
  bool isMemoryDeckRewarded(String deckId) =>
      isLoggedIn && _rewardedMemoryDeckIds.contains(deckId);

  static String isoDateKey(DateTime dt) {
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d';
  }

  static String _todayIsoDate() => isoDateKey(DateTime.now());

  bool isDateFlameLit(DateTime date) {
    if (!isLoggedIn) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    if (day.isAfter(today)) return false;

    final key = isoDateKey(day);
    if (_activeLoginDates.contains(key)) return true;

    final last = _lastPuzzleCompletedDate;
    if (last != null && _dailyPuzzleStreak > 0) {
      final endDay = DateTime(last.year, last.month, last.day);
      final startDay = endDay.subtract(Duration(days: _dailyPuzzleStreak - 1));
      if (!day.isBefore(startDay) && !day.isAfter(endDay)) {
        return true;
      }
    }
    return false;
  }

  Future<void> _recordTodayActiveLogin() async {
    if (!isLoggedIn) return;
    final scope = currentUserId;
    if (scope == null) return;
    final todayKey = _todayIsoDate();
    if (_activeLoginDates.contains(todayKey)) return;
    _activeLoginDates.add(todayKey);
    await TourStorage.setString(
      'lakon_streak_dates_$scope',
      _activeLoginDates.join(','),
    );
  }

  Future<void> ensureGameProgressLoaded() async {
    final scope = currentUserId ?? 'guest';
    if (_loadedGameScopeKey == scope) return;
    _loadedGameScopeKey = scope;

    _completedMemoryDeckIds.clear();
    _rewardedMemoryDeckIds.clear();
    _activeLoginDates.clear();
    _memoryPoints = 0;

    final rawMemory =
        await TourStorage.getString('lakon_memory_decks_$scope');
    if (rawMemory != null && rawMemory.isNotEmpty) {
      _completedMemoryDeckIds.addAll(
        rawMemory.split(',').where((e) => e.trim().isNotEmpty),
      );
    }

    final rawRewardedMemory =
        await TourStorage.getString('lakon_rewarded_memory_decks_$scope');
    if (rawRewardedMemory != null && rawRewardedMemory.isNotEmpty) {
      _rewardedMemoryDeckIds.addAll(
        rawRewardedMemory.split(',').where((e) => e.trim().isNotEmpty),
      );
    }

    final rawMemoryPts =
        await TourStorage.getString('lakon_memory_points_$scope');
    final parsedMemoryPts = int.tryParse(rawMemoryPts ?? '');
    if (parsedMemoryPts != null && parsedMemoryPts >= 0) {
      _memoryPoints = parsedMemoryPts;
    } else if (_rewardedMemoryDeckIds.isNotEmpty) {
      // Backfill estimasi poin dek memory untuk akun yang sudah menyelesaikan sebelum pelacakan terpisah.
      const defaultDeckRewards = <String, int>{
        'borobudur_story': 35,
        'prambanan_ramayana': 40,
      };
      int backfill = 0;
      for (final id in _rewardedMemoryDeckIds) {
        backfill += defaultDeckRewards[id] ?? 30;
      }
      _memoryPoints = backfill;
      await TourStorage.setString(
        'lakon_memory_points_$scope',
        _memoryPoints.toString(),
      );
    }

    final rawStreakDates =
        await TourStorage.getString('lakon_streak_dates_$scope');
    if (rawStreakDates != null && rawStreakDates.isNotEmpty) {
      _activeLoginDates.addAll(
        rawStreakDates.split(',').where((e) => e.trim().isNotEmpty),
      );
    }

    final savedCustomName =
        await TourStorage.getString('lakon_custom_name_$scope');
    if (savedCustomName != null && savedCustomName.trim().isNotEmpty) {
      _userName = savedCustomName.trim();
    }
    final savedCustomAvatar =
        await TourStorage.getString('lakon_custom_avatar_$scope');
    if (savedCustomAvatar == '__none__') {
      _avatarUrl = null;
    } else if (savedCustomAvatar != null &&
        savedCustomAvatar.trim().isNotEmpty) {
      _avatarUrl = savedCustomAvatar.trim();
    }

    if (isLoggedIn) {
      await _recordTodayActiveLogin();
    }
    notifyListeners();
  }
  bool get hasCompletedTodayPuzzle {
    if (!isLoggedIn) return false;
    final last = _lastPuzzleCompletedDate;
    if (last == null) return false;
    final now = DateTime.now();
    return last.year == now.year &&
        last.month == now.month &&
        last.day == now.day;
  }

  int get completedCount => _completedTempleIds.length;
  int get remainingCount =>
      (totalTargets - completedCount).clamp(0, totalTargets);

  bool isSectionRead(String templeId, String section) =>
      _readSections[templeId]?.contains(section) ?? false;

  int sectionCountFor(String templeId) {
    final read = _readSections[templeId];
    if (read == null) return 0;
    int count = 0;
    if (read.contains('sejarah')) count++;
    if (read.contains('budaya')) count++;
    return count;
  }

  int templeReadPercent(String templeId) => sectionCountFor(templeId) * 50;

  int get completedSectionsCount {
    int total = 0;
    for (final lesson in lessons) {
      total += sectionCountFor(lesson.templeId);
    }
    return total;
  }

  bool get isAllSejarahRead =>
      lessons.every((l) => isSectionRead(l.templeId, 'sejarah'));

  bool get isAllBudayaRead =>
      lessons.every((l) => isSectionRead(l.templeId, 'budaya'));

  String nextUnreadSectionFor(String templeId) {
    final readSejarah = isSectionRead(templeId, 'sejarah');
    final readBudaya = isSectionRead(templeId, 'budaya');
    if (readSejarah && !readBudaya) return 'budaya';
    return 'sejarah';
  }

  double get progressRatio => totalSectionTargets == 0
      ? 0.0
      : (completedSectionsCount / totalSectionTargets).clamp(0.0, 1.0);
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
    if (!isLoggedIn || _leaderboardKuis.isEmpty) return 0;
    final myUid = currentUserId;

    final sorted = List<UserProfile>.from(_leaderboardKuis);
    final useQuizPts = sorted.any((p) => p.quizPoints > 0);
    sorted.sort((a, b) =>
        useQuizPts ? b.quizPoints.compareTo(a.quizPoints) : b.xp.compareTo(a.xp));

    final idx = sorted.indexWhere((p) => p.id == myUid);
    if (idx >= 0) return idx + 1;

    final myScore = useQuizPts ? quizPoints : _points;
    int higherCount = 0;
    for (final p in sorted) {
      final pScore = useQuizPts ? p.quizPoints : p.xp;
      if (pScore > myScore) higherCount++;
    }
    return higherCount + 1;
  }

  bool isTempleCompleted(String templeId) =>
      _completedTempleIds.contains(templeId);

  Set<String> readSectionsFor(String templeId) =>
      Set.unmodifiable(_readSections[templeId] ?? const <String>{});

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
    _completedPuzzleIds.clear();
    _rewardedPuzzleIds.clear();
    _completedMemoryDeckIds.clear();
    _rewardedMemoryDeckIds.clear();
    _activeLoginDates.clear();
    _loadedGameScopeKey = null;
    _puzzlePoints = 0;
    _memoryPoints = 0;
    _quizPoints = 0;
    _dailyPuzzleStreak = 0;
    _lastPuzzleCompletedDate = null;
    _leaderboardKuis = const [];
    _leaderboardPermainan = const [];
    _leaderboardApi = const [];
    notifyListeners();
    refreshLeaderboard();
  }

  /// Sinkronisasi penuh saat user berhasil Login Google (termasuk migrasi progres tamu!).
  Future<void> syncWithSupabaseIfLoggedIn() async {
    if (!isLoggedIn) return;
    if (_isSyncing) {
      _pendingResync = true;
      return;
    }
    _isSyncing = true;
    try {
      await ensureGameProgressLoaded();
      final repo = LakonRepository();

      // Simpan daftar bacaan per bagian & poin lokal yang mungkin sudah didapat saat mode Tamu
      final guestSectionsSnapshot = <String, Set<String>>{};
      _readSections.forEach((templeId, sections) {
        if (sections.isNotEmpty) {
          guestSectionsSnapshot[templeId] = Set<String>.from(sections);
        }
      });
      final guestPointsSnapshot = _points;

      final profile = await repo.ensureAndGetUserProfile(
        initialXp: guestPointsSnapshot,
      );

      if (profile != null) {
        if (profile.username != null && profile.username!.trim().isNotEmpty) {
          _userName = profile.username!.trim();
        }
        final remoteAvatar = profile.avatarUrl?.trim();
        _avatarUrl = (remoteAvatar != null && remoteAvatar.isNotEmpty)
            ? remoteAvatar
            : null;
        _points = profile.xp > guestPointsSnapshot
            ? profile.xp
            : guestPointsSnapshot;
        _quizPoints = profile.quizPoints;
        _puzzlePoints = profile.puzzlePoints;
        if (profile.memoryPoints > _memoryPoints) {
          _memoryPoints = profile.memoryPoints;
        }
        _lastPuzzleCompletedDate = profile.lastPuzzleDate;
        _dailyPuzzleStreak = profile.puzzleStreak;
        if (profile.id.length >= 6) {
          _passportCode = profile.id.substring(0, 6).toUpperCase();
        }
      }

      final streakRes = await repo.claimDailyLoginStreak();
      if (streakRes != null) {
        final serverStreak = streakRes['puzzle_streak'];
        _dailyPuzzleStreak = serverStreak is int
            ? serverStreak
            : int.tryParse(serverStreak?.toString() ?? '1') ?? 1;
        final rawDate = streakRes['last_puzzle_date']?.toString();
        final parsed = rawDate != null && rawDate.isNotEmpty
            ? DateTime.tryParse(rawDate)?.toLocal()
            : null;
        _lastPuzzleCompletedDate = parsed ?? DateTime.now();
      }
      await _recordTodayActiveLogin();
      notifyListeners();

      // Sinkronkan bagian Sejarah/Budaya yang sempat dibaca saat mode Tamu ke Supabase
      for (final entry in guestSectionsSnapshot.entries) {
        for (final sec in entry.value) {
          await repo.completeTempleSection(
            templeId: entry.key,
            section: sec,
          );
        }
      }

      final progressRows = await repo.fetchUserProgressRows();
      for (final row in progressRows) {
        if (lessonById(row.templeId) == null) continue;
        final set = _readSections.putIfAbsent(row.templeId, () => <String>{});
        if (row.sejarahRead) set.add('sejarah');
        if (row.budayaRead) set.add('budaya');

        final pct = templeReadPercent(row.templeId);
        if (pct > 0) {
          _readingScrollProgress[row.templeId] = pct / 100.0;
        }
        if (row.sejarahRead && row.budayaRead) {
          if (!_completedTempleIds.contains(row.templeId)) {
            _completedTempleIds.add(row.templeId);
          }
        }
      }

      final donePuzzles = await repo.fetchCompletedPuzzleIds();
      if (donePuzzles.isNotEmpty) {
        _completedPuzzleIds.addAll(donePuzzles);
        _rewardedPuzzleIds.addAll(donePuzzles);
      }

      final doneMemory = await repo.fetchCompletedMemoryDeckIds();
      if (doneMemory.isNotEmpty) {
        _completedMemoryDeckIds.addAll(doneMemory);
        _rewardedMemoryDeckIds.addAll(doneMemory);
      }

      await refreshLeaderboard();
    } catch (e) {
      debugPrint('Sync learning progress error: $e');
    } finally {
      _isSyncing = false;
      if (_pendingResync && isLoggedIn) {
        _pendingResync = false;
        syncWithSupabaseIfLoggedIn();
      }
    }
  }

  Future<void> refreshLeaderboard() async {
    if (_leaderboardLoading) return;
    _leaderboardLoading = true;
    await Future<void>.microtask(() {});
    notifyListeners();
    try {
      final snap = await LakonRepository().fetchCategoryLeaderboards();
      _leaderboardKuis = snap.kuisTop10;
      _leaderboardPermainan = snap.permainanTop10;
      _leaderboardApi = snap.apiTop10;
    } finally {
      _leaderboardLoading = false;
      notifyListeners();
    }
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

    final sec = section == 'budaya' ? 'budaya' : 'sejarah';
    if (isSectionRead(templeId, sec)) {
      notifyListeners();
      return false;
    }

    _readSections.putIfAbsent(templeId, () => <String>{}).add(sec);
    _readingScrollProgress[templeId] = templeReadPercent(templeId) / 100.0;

    if (sectionCountFor(templeId) >= 2 &&
        !_completedTempleIds.contains(templeId)) {
      _completedTempleIds.add(templeId);
    }

    _points += sectionXpReward;
    notifyListeners();

    final rpcRes = await LakonRepository().completeTempleSection(
      templeId: templeId,
      section: sec,
    );
    if (rpcRes != null && rpcRes['total_xp'] is int) {
      final serverXp = rpcRes['total_xp'] as int;
      if (serverXp > _points) {
        _points = serverXp;
      }
    }
    if (isLoggedIn) {
      await refreshLeaderboard();
    } else {
      notifyListeners();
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
    _quizPoints += earnedPoints;
    notifyListeners();

    if (earnedPoints > 0) {
      final rpcRes = await LakonRepository().addQuizXpToProfile(earnedPoints);
      if (rpcRes != null) {
        final serverXp = rpcRes['total_xp'];
        final serverQuiz = rpcRes['quiz_points'];
        if (serverXp is int) _points = serverXp;
        if (serverQuiz is int) _quizPoints = serverQuiz;
      }
      await refreshLeaderboard();
    }
  }

  /// Mencatat penyelesaian mini-game Puzzle Foto Candi 4x4 & poin puzzle.
  /// Poin puzzle hanya bertambah jika user sudah login; api harian hanya dari login.
  Future<int> recordPuzzleCompletion({
    required String templeId,
    required int earnedPoints,
    int elapsedSeconds = 90,
    int stars = 1,
  }) async {
    if (!isLoggedIn) {
      notifyListeners();
      return 0;
    }

    _completedPuzzleIds.add(templeId);

    final alreadyRewarded = _rewardedPuzzleIds.contains(templeId);
    final candidateAward =
        alreadyRewarded || earnedPoints <= 0 ? 0 : earnedPoints.clamp(10, 50);

    final rpcRes = await LakonRepository().completeCandiPuzzle(
      templeId: templeId,
      earnedPoints: earnedPoints.clamp(10, 50),
      elapsedSeconds: elapsedSeconds,
      stars: stars,
    );

    int actualAwarded = 0;
    if (rpcRes != null) {
      final serverAdded = rpcRes['added_points'];
      final serverXp = rpcRes['total_xp'];
      final serverPuzzlePts = rpcRes['puzzle_points'];

      actualAwarded = serverAdded is int
          ? serverAdded
          : int.tryParse(serverAdded?.toString() ?? '0') ?? 0;
      if (serverXp is int) {
        _points = serverXp;
      } else {
        _points += actualAwarded;
      }
      if (serverPuzzlePts is int) {
        _puzzlePoints = serverPuzzlePts;
      } else {
        _puzzlePoints += actualAwarded;
      }
      _rewardedPuzzleIds.add(templeId);
    } else {
      if (candidateAward > 0) {
        _rewardedPuzzleIds.add(templeId);
        _points += candidateAward;
        _puzzlePoints += candidateAward;
        actualAwarded = candidateAward;
      }
    }

    notifyListeners();
    await refreshLeaderboard();
    return actualAwarded;
  }

  /// Mencatat penyelesaian mini-game Memory Relief & Artefak.
  Future<int> recordMemoryDeckCompletion({
    required String deckId,
    required int earnedPoints,
  }) async {
    _completedMemoryDeckIds.add(deckId);
    final scope = currentUserId ?? 'guest';
    await TourStorage.setString(
      'lakon_memory_decks_$scope',
      _completedMemoryDeckIds.join(','),
    );

    if (!isLoggedIn) {
      notifyListeners();
      return 0;
    }

    final alreadyRewarded = _rewardedMemoryDeckIds.contains(deckId);
    final candidateAward = alreadyRewarded ? 0 : earnedPoints.clamp(15, 40);

    final rpcRes = await LakonRepository().completeMemoryDeck(
      deckId: deckId,
      earnedPoints: earnedPoints.clamp(15, 40),
    );

    int actualAward = 0;
    if (rpcRes != null) {
      final rawAdded = rpcRes['added_points'];
      actualAward = rawAdded is int
          ? rawAdded
          : int.tryParse(rawAdded?.toString() ?? '0') ?? 0;
      if (rpcRes['total_xp'] is int) _points = rpcRes['total_xp'] as int;
      if (rpcRes['memory_points'] is int) {
        _memoryPoints = rpcRes['memory_points'] as int;
      } else {
        _memoryPoints += actualAward;
      }
      _rewardedMemoryDeckIds.add(deckId);
    } else if (candidateAward > 0) {
      actualAward = candidateAward;
      _rewardedMemoryDeckIds.add(deckId);
      _memoryPoints += actualAward;
      _points += actualAward;
    }

    if (actualAward > 0 || rpcRes != null) {
      await TourStorage.setString(
        'lakon_rewarded_memory_decks_$scope',
        _rewardedMemoryDeckIds.join(','),
      );
      await TourStorage.setString(
        'lakon_memory_points_$scope',
        _memoryPoints.toString(),
      );
      await refreshLeaderboard();
    }

    notifyListeners();
    return actualAward;
  }

  Future<bool> updateProfile({
    required String name,
    String? role,
    String? avatarUrl,
    bool clearAvatar = false,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isNotEmpty) {
      _userName = cleanName;
    }
    if (role != null && role.trim().isNotEmpty) {
      _userRole = role.trim();
    }
    if (clearAvatar) {
      _avatarUrl = null;
    } else if (avatarUrl != null && avatarUrl.trim().isNotEmpty) {
      _avatarUrl = avatarUrl.trim();
    }
    notifyListeners();

    final scope = currentUserId ?? 'guest';
    if (cleanName.isNotEmpty) {
      await TourStorage.setString('lakon_custom_name_$scope', cleanName);
    }
    if (clearAvatar) {
      await TourStorage.setString('lakon_custom_avatar_$scope', '__none__');
    } else if (avatarUrl != null && avatarUrl.trim().isNotEmpty) {
      await TourStorage.setString(
        'lakon_custom_avatar_$scope',
        avatarUrl.trim(),
      );
    }

    if (!isLoggedIn) {
      return true;
    }

    final synced = await LakonRepository().updateUserProfile(
      username: _userName,
      avatarUrl: _avatarUrl,
      clearAvatar: clearAvatar,
    );
    await refreshLeaderboard();
    notifyListeners();
    return synced;
  }

  void resetLocalProgress() {
    _completedTempleIds.clear();
    _readSections.clear();
    _readingScrollProgress.clear();
    _completedPuzzleIds.clear();
    _rewardedPuzzleIds.clear();
    _completedMemoryDeckIds.clear();
    _rewardedMemoryDeckIds.clear();
    _activeLoginDates.clear();
    _loadedGameScopeKey = null;
    _puzzlePoints = 0;
    _memoryPoints = 0;
    _quizPoints = 0;
    _dailyPuzzleStreak = 0;
    _lastPuzzleCompletedDate = null;
    if (!isLoggedIn) {
      _points = 0;
    }
    _lastQuizPointsEarned = 0;
    _hasCompletedQuiz = false;
    notifyListeners();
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
