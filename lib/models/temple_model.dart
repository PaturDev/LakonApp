class UserProgressData {
  final String? id;
  final String userId;
  final String templeId;
  final int currentProgress;
  final bool isCompleted;
  final bool sejarahRead;
  final bool budayaRead;

  const UserProgressData({
    this.id,
    required this.userId,
    required this.templeId,
    this.currentProgress = 0,
    this.isCompleted = false,
    this.sejarahRead = false,
    this.budayaRead = false,
  });

  factory UserProgressData.fromMap(Map<String, dynamic> map) {
    final completed = map['is_completed'] == true;
    final sejarahRead = map.containsKey('sejarah_read')
        ? map['sejarah_read'] == true
        : completed;
    final budayaRead = map.containsKey('budaya_read')
        ? map['budaya_read'] == true
        : completed;

    return UserProgressData(
      id: map['id']?.toString(),
      userId: map['user_id']?.toString() ?? '',
      templeId: map['temple_id']?.toString() ?? '',
      currentProgress: map['current_progress'] is int
          ? map['current_progress']
          : int.tryParse(map['current_progress']?.toString() ?? '0') ?? 0,
      isCompleted: completed,
      sejarahRead: sejarahRead,
      budayaRead: budayaRead,
    );
  }
}

class UserProfile {
  final String id;
  final String? username;
  final String? avatarUrl;
  final int xp;
  final int quizPoints;
  final int puzzleStreak;
  final DateTime? lastPuzzleDate;
  final int puzzlePoints;
  final int memoryPoints;

  const UserProfile({
    required this.id,
    this.username,
    this.avatarUrl,
    this.xp = 0,
    this.quizPoints = 0,
    this.puzzleStreak = 0,
    this.lastPuzzleDate,
    this.puzzlePoints = 0,
    this.memoryPoints = 0,
  });

  int get gamePoints => puzzlePoints + memoryPoints;

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    final rawLastDate = map['last_puzzle_date']?.toString();
    int parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '0') ?? 0;
    return UserProfile(
      id: map['id']?.toString() ?? '',
      username: map['username']?.toString() ?? 'Penjelajah Candi',
      avatarUrl: map['avatar_url']?.toString(),
      xp: parseInt(map['xp']),
      quizPoints: parseInt(map['quiz_points']),
      puzzleStreak: parseInt(map['puzzle_streak']),
      lastPuzzleDate: rawLastDate != null && rawLastDate.isNotEmpty
          ? DateTime.tryParse(rawLastDate)
          : null,
      puzzlePoints: parseInt(map['puzzle_points']),
      memoryPoints: parseInt(map['memory_points']),
    );
  }
}

class LeaderboardSnapshot {
  final List<UserProfile> kuisTop10;
  final List<UserProfile> permainanTop10;
  final List<UserProfile> apiTop10;
  final bool fromRpc;

  const LeaderboardSnapshot({
    this.kuisTop10 = const [],
    this.permainanTop10 = const [],
    this.apiTop10 = const [],
    this.fromRpc = false,
  });
}
