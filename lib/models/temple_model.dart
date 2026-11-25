class Temple {
  final String id;
  final int orderIndex;
  final String name;
  final String? era;
  final String? location;
  final String? shortDescription;
  final String? heroImageUrl;
  final String? audioDuration;
  final String? model3dUrl;
  final List<dynamic> detailSections;

  // Progres lokal / gabungan user_progress
  final bool isCompleted;
  final bool isLocked;
  final int currentProgress;

  const Temple({
    required this.id,
    required this.orderIndex,
    required this.name,
    this.era,
    this.location,
    this.shortDescription,
    this.heroImageUrl,
    this.audioDuration,
    this.model3dUrl,
    this.detailSections = const [],
    this.isCompleted = false,
    this.isLocked = false,
    this.currentProgress = 0,
  });

  factory Temple.fromMap(Map<String, dynamic> map, {bool isCompleted = false, bool isLocked = false, int progress = 0}) {
    List<dynamic> sections = [];
    if (map['detail_sections'] != null) {
      if (map['detail_sections'] is List) {
        sections = List<dynamic>.from(map['detail_sections']);
      }
    }

    return Temple(
      id: map['id']?.toString() ?? '',
      orderIndex: map['order_index'] is int ? map['order_index'] : int.tryParse(map['order_index']?.toString() ?? '1') ?? 1,
      name: map['name']?.toString() ?? '',
      era: map['era']?.toString(),
      location: map['location']?.toString(),
      shortDescription: map['short_description']?.toString(),
      heroImageUrl: map['hero_image_url']?.toString(),
      audioDuration: map['audio_duration']?.toString(),
      model3dUrl: map['model_3d_url']?.toString(),
      detailSections: sections,
      isCompleted: isCompleted,
      isLocked: isLocked,
      currentProgress: progress,
    );
  }

  Temple copyWith({
    bool? isCompleted,
    bool? isLocked,
    int? currentProgress,
  }) {
    return Temple(
      id: id,
      orderIndex: orderIndex,
      name: name,
      era: era,
      location: location,
      shortDescription: shortDescription,
      heroImageUrl: heroImageUrl,
      audioDuration: audioDuration,
      model3dUrl: model3dUrl,
      detailSections: detailSections,
      isCompleted: isCompleted ?? this.isCompleted,
      isLocked: isLocked ?? this.isLocked,
      currentProgress: currentProgress ?? this.currentProgress,
    );
  }
}

class UserProgressData {
  final String? id;
  final String userId;
  final String templeId;
  final int currentProgress;
  final bool isCompleted;

  const UserProgressData({
    this.id,
    required this.userId,
    required this.templeId,
    this.currentProgress = 0,
    this.isCompleted = false,
  });

  factory UserProgressData.fromMap(Map<String, dynamic> map) {
    return UserProgressData(
      id: map['id']?.toString(),
      userId: map['user_id']?.toString() ?? '',
      templeId: map['temple_id']?.toString() ?? '',
      currentProgress: map['current_progress'] is int ? map['current_progress'] : int.tryParse(map['current_progress']?.toString() ?? '0') ?? 0,
      isCompleted: map['is_completed'] == true,
    );
  }
}

class UserProfile {
  final String id;
  final String? username;
  final String? avatarUrl;
  final int xp;

  const UserProfile({
    required this.id,
    this.username,
    this.avatarUrl,
    this.xp = 0,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id']?.toString() ?? '',
      username: map['username']?.toString() ?? 'Penjelajah Candi',
      avatarUrl: map['avatar_url']?.toString(),
      xp: map['xp'] is int ? map['xp'] : int.tryParse(map['xp']?.toString() ?? '0') ?? 0,
    );
  }
}
