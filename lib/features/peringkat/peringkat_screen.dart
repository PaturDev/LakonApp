import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/temple_model.dart';
import '../../services/learning_progress_service.dart';
import '../../widgets/lakon_asset_icon.dart';
import '../../widgets/lakon_avatar.dart';
import '../auth/login_screen.dart';
import '../home/widgets/christmas_hero_effects.dart';

const List<String> _kLoraFallback = ['Georgia', 'serif'];
const List<String> _kInterFallback = ['Roboto', 'sans-serif'];

enum PeringkatCategory {
  kuis,
  permainan,
  api,
}

class _RankItem {
  final String id;
  final String initials;
  final String firstName;
  final String displayName;
  final String? avatarUrl;
  final int value;
  final bool isMe;

  const _RankItem({
    required this.id,
    required this.initials,
    required this.firstName,
    required this.displayName,
    this.avatarUrl,
    required this.value,
    this.isMe = false,
  });
}

class PeringkatScreen extends StatefulWidget {
  final bool showBackButton;

  const PeringkatScreen({
    super.key,
    this.showBackButton = false,
  });

  @override
  State<PeringkatScreen> createState() => _PeringkatScreenState();
}

class _PeringkatScreenState extends State<PeringkatScreen> {
  final LearningProgressService _progress = LearningProgressService.instance;
  PeringkatCategory _category = PeringkatCategory.kuis;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _progress.refreshLeaderboard();
      }
    });
  }

  static String _initialsOf(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'PJ';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  static String _firstNameOf(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    return parts.isEmpty ? 'Penjelajah' : parts.first;
  }

  List<_RankItem> _buildEntriesFor(PeringkatCategory category) {
    final isLoggedIn = _progress.isLoggedIn;
    final myUid = isLoggedIn ? _progress.currentUserId : null;

    final List<UserProfile> rawList;
    switch (category) {
      case PeringkatCategory.kuis:
        rawList = _progress.leaderboardKuis;
      case PeringkatCategory.permainan:
        rawList = _progress.leaderboardPermainan;
      case PeringkatCategory.api:
        rawList = _progress.leaderboardApi;
    }

    final useQuizPts = rawList.any((p) => p.quizPoints > 0);
    final items = <_RankItem>[];

    for (final profile in rawList) {
      final isMe = myUid != null && profile.id == myUid;
      final rawName = (profile.username ?? '').trim();
      final resolvedName = isMe && _progress.userName.trim().isNotEmpty
          ? _progress.userName.trim()
          : (rawName.isNotEmpty ? rawName : 'Penjelajah');
      final resolvedAvatar = isMe ? _progress.avatarUrl : profile.avatarUrl;
      final int value;
      switch (category) {
        case PeringkatCategory.kuis:
          final base = useQuizPts ? profile.quizPoints : profile.xp;
          final local = useQuizPts ? _progress.quizPoints : _progress.points;
          value = isMe && local > base ? local : base;
        case PeringkatCategory.permainan:
          final base = profile.gamePoints;
          final local = _progress.totalGamePoints;
          value = isMe && local > base ? local : base;
        case PeringkatCategory.api:
          final base = profile.puzzleStreak;
          final local = _progress.dailyPuzzleStreak;
          value = isMe && local > base ? local : base;
      }

      if (value <= 0) continue;

      items.add(
        _RankItem(
          id: profile.id,
          initials: _initialsOf(resolvedName),
          firstName: _firstNameOf(resolvedName),
          displayName: isMe ? '$resolvedName · Kamu' : resolvedName,
          avatarUrl: resolvedAvatar,
          value: value,
          isMe: isMe,
        ),
      );
    }

    items.sort((a, b) => b.value.compareTo(a.value));
    return items.take(10).toList();
  }

  String _unitLabel(PeringkatCategory category) {
    switch (category) {
      case PeringkatCategory.kuis:
      case PeringkatCategory.permainan:
        return 'Poin';
      case PeringkatCategory.api:
        return 'Hari';
    }
  }

  String _formatValue(int val, PeringkatCategory category) {
    final formatted = LearningProgressService.formatPoints(val);
    return '$formatted ${_unitLabel(category)}';
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final isCompact = screenW < 375;
    final isDesktop = screenW >= 820;
    final hPad = isDesktop ? 32.0 : (isCompact ? 14.0 : 18.0);

    final Widget bodyContent = ColoredBox(
      color: const Color(0xFF2B2621),
      child: SafeArea(
        top: widget.showBackButton || !kIsWeb,
        bottom: widget.showBackButton,
        child: ListenableBuilder(
          listenable: _progress,
          builder: (context, _) {
            final isLoggedIn = _progress.isLoggedIn;
            final isLoading = _progress.isLeaderboardLoading;
            final entries = _buildEntriesFor(_category);

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: ListView(
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    hPad,
                    isCompact ? 14 : 18,
                    hPad,
                    32,
                  ),
                  children: [
                    // 1. Header Papan Peringkat
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (widget.showBackButton) ...[
                          MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onTap: () => Navigator.maybePop(context),
                              child: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF342D26),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 16,
                                  color: Color(0xFFF3ECE0),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ] else ...[
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: const Color(0xFF342D26),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.leaderboard_outlined,
                              size: 20,
                              color: Color(0xFFD5B87A),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Papan Peringkat',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Lora',
                                  fontFamilyFallback: _kLoraFallback,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFF3ECE0),
                                ),
                              ),
                              Text(
                                '10 Besar Penjelajah Nusantara',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontFamilyFallback: _kInterFallback,
                                  fontSize: 11.5,
                                  color: Color(0xFFB5A895),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: isLoading
                                ? null
                                : () {
                                    HapticFeedback.selectionClick();
                                    _progress.refreshLeaderboard();
                                  },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF342D26),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (isLoading)
                                    const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFFE8C868),
                                      ),
                                    )
                                  else
                                    const Icon(
                                      Icons.refresh_rounded,
                                      size: 16,
                                      color: Color(0xFFE8C868),
                                    ),
                                  if (!isCompact) ...[
                                    const SizedBox(width: 5),
                                    const Text(
                                      'Segarkan',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontFamilyFallback: _kInterFallback,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFFF3ECE0),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // 2. Info Mode Tamu (Bisa melihat peringkat, wajib login untuk masuk daftar)
                    if (!isLoggedIn) ...[
                      _buildGuestBanner(context, isCompact: isCompact),
                      const SizedBox(height: 14),
                    ],

                    // 3. Switcher 3 Kategori: Kuis | Permainan | Api
                    _buildCategoryTabs(isCompact: isCompact),
                    const SizedBox(height: 16),

                    // 4. Kartu Ringkasan Kategori & Status Posisi Sendiri
                    ChristmasSnowCap(
                      borderRadius: 8,
                      height: 10,
                      variant: 1,
                      child: _buildCategorySummaryCard(
                        entries: entries,
                        isLoggedIn: isLoggedIn,
                        isCompact: isCompact,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 5. Isi 10 Besar (Podium #1-#3 + Daftar #4-#10)
                    if (entries.isEmpty)
                      _buildEmptyLeaderboardState(isLoading: isLoading)
                    else ...[
                      _buildTopThreePodium(entries, isCompact: isCompact),
                      if (entries.length > 3) ...[
                        const SizedBox(height: 18),
                        _buildRankTableHeader(),
                        const SizedBox(height: 8),
                        ...List.generate(entries.length - 3, (idx) {
                          final rank = idx + 4;
                          final entry = entries[rank - 1];
                          return _buildRankRow(
                            rank: rank,
                            entry: entry,
                            category: _category,
                          );
                        }),
                      ],
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );

    if (widget.showBackButton) {
      return Scaffold(
        backgroundColor: const Color(0xFF2B2621),
        body: bodyContent,
      );
    }
    return bodyContent;
  }

  Widget _buildGuestBanner(BuildContext context, {required bool isCompact}) {
    return Container(
      padding: EdgeInsets.all(isCompact ? 12 : 14),
      decoration: BoxDecoration(
        color: const Color(0xFF383129),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFF28221D),
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.visibility_outlined,
              size: 17,
              color: Color(0xFFE8C868),
            ),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mode Tamu · Akses Lihat 10 Besar',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: _kInterFallback,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF3ECE0),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Untuk masuk & mencatat namamu ke peringkat, silakan login terlebih dahulu.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: _kInterFallback,
                    fontSize: 11,
                    height: 1.35,
                    color: Color(0xFFCBBBA2),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LoginScreen(canPopOnClose: true),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFC9AC72),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Masuk',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: _kInterFallback,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF231E18),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs({required bool isCompact}) {
    const categories = PeringkatCategory.values;
    final activeIdx = categories.indexOf(_category);

    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF383129),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: Alignment(
              activeIdx == 0 ? -1.0 : (activeIdx == 1 ? 0.0 : 1.0),
              0,
            ),
            child: FractionallySizedBox(
              widthFactor: 1 / 3,
              heightFactor: 1.0,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFC9AC72),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ),
          Row(
            children: categories.map((cat) {
              final selected = cat == _category;
              final color =
                  selected ? const Color(0xFF231E18) : const Color(0xFFD4C7B0);
              final label = switch (cat) {
                PeringkatCategory.kuis => 'Kuis',
                PeringkatCategory.permainan => 'Permainan',
                PeringkatCategory.api => 'Api',
              };
              final Widget icon = switch (cat) {
                PeringkatCategory.kuis => LakonAssetIcon(
                    LakonAssetIcon.quiz,
                    size: isCompact ? 13 : 14.5,
                    color: color,
                    fallbackIcon: Icons.quiz_outlined,
                  ),
                PeringkatCategory.permainan => Icon(
                    Icons.sports_esports_outlined,
                    size: isCompact ? 14 : 15.5,
                    color: color,
                  ),
                PeringkatCategory.api => Icon(
                    Icons.local_fire_department_rounded,
                    size: isCompact ? 14 : 15.5,
                    color: color,
                  ),
              };

              return Expanded(
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (_category == cat) return;
                      HapticFeedback.selectionClick();
                      setState(() => _category = cat);
                    },
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          icon,
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: _kInterFallback,
                                fontSize: isCompact ? 11.5 : 12.5,
                                fontWeight:
                                    selected ? FontWeight.w700 : FontWeight.w500,
                                color: color,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySummaryCard({
    required List<_RankItem> entries,
    required bool isLoggedIn,
    required bool isCompact,
  }) {
    final String heading;
    final String description;
    final int myScore;

    switch (_category) {
      case PeringkatCategory.kuis:
        heading = '10 Besar Peringkat Kuis';
        description = 'Diurutkan dari akumulasi poin Kuis Candi tertinggi.';
        myScore = _progress.quizPoints > 0
            ? _progress.quizPoints
            : _progress.points;
      case PeringkatCategory.permainan:
        heading = '10 Besar Peringkat Permainan';
        description = 'Gabungan poin dari Puzzle Foto Candi & Memory Candi.';
        myScore = _progress.totalGamePoints;
      case PeringkatCategory.api:
        heading = '10 Besar Peringkat Api';
        description = 'Konsistensi hari berturut-turut menyalakan api login.';
        myScore = _progress.dailyPuzzleStreak;
    }

    final myIndex = entries.indexWhere((e) => e.isMe);
    final String statusText;
    if (!isLoggedIn) {
      statusText = 'Login untuk bersaing di 10 besar';
    } else if (myIndex >= 0) {
      statusText =
          'Posisimu: #${myIndex + 1} · ${_formatValue(entries[myIndex].value, _category)}';
    } else if (myScore > 0) {
      statusText =
          'Skormu saat ini: ${_formatValue(myScore, _category)} (belum masuk 10 besar)';
    } else {
      statusText = _category == PeringkatCategory.api
          ? 'Api harianmu menyala saat login rutin tiap hari'
          : 'Mulai kumpulkan poin agar masuk ke 10 besar';
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isCompact ? 14 : 16),
      decoration: BoxDecoration(
        color: const Color(0xFF342D26),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: const TextStyle(
              fontFamily: 'Lora',
              fontFamilyFallback: _kLoraFallback,
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFFF3ECE0),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            description,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: _kInterFallback,
              fontSize: 11.5,
              color: Color(0xFFCBBBA2),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFF28221D),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                Icon(
                  isLoggedIn ? Icons.stars_rounded : Icons.lock_open_rounded,
                  size: 15,
                  color: const Color(0xFFE8C868),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    statusText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: _kInterFallback,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFE8C868),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopThreePodium(
    List<_RankItem> entries, {
    required bool isCompact,
  }) {
    final first = entries.isNotEmpty ? entries[0] : null;
    final second = entries.length > 1 ? entries[1] : null;
    final third = entries.length > 2 ? entries[2] : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Opacity(
            opacity: second != null ? 1.0 : 0.35,
            child: _buildPodiumColumn(
              item: second,
              rankLabel: 'Peringkat 2',
              podiumHeight: isCompact ? 64 : 72,
              isFirst: false,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildPodiumColumn(
            item: first,
            rankLabel: 'Peringkat 1',
            podiumHeight: isCompact ? 80 : 88,
            isFirst: true,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Opacity(
            opacity: third != null ? 1.0 : 0.35,
            child: _buildPodiumColumn(
              item: third,
              rankLabel: 'Peringkat 3',
              podiumHeight: isCompact ? 58 : 64,
              isFirst: false,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPodiumColumn({
    required _RankItem? item,
    required String rankLabel,
    required double podiumHeight,
    required bool isFirst,
  }) {
    final valueText =
        item != null ? _formatValue(item.value, _category) : '—';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isFirst) ...[
          const Icon(
            Icons.workspace_premium_outlined,
            size: 22,
            color: Color(0xFFE8C868),
          ),
          const SizedBox(height: 5),
        ],
        LakonAvatar(
          avatarUrl: item?.avatarUrl,
          initials: item?.initials ?? '—',
          size: isFirst ? 50 : 44,
          backgroundColor: (item?.isMe ?? false)
              ? const Color(0xFFE8C868)
              : const Color(0xFFE2D2B3),
          textColor: const Color(0xFF2B241B),
          fontSize: isFirst ? 14 : 13,
        ),
        const SizedBox(height: 6),
        Text(
          item?.firstName ?? 'Kosong',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: _kInterFallback,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFFEDE4D3),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          height: podiumHeight,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          decoration: BoxDecoration(
            gradient: isFirst
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF50483E), Color(0xFF3A332C)],
                  )
                : null,
            color: isFirst ? null : const Color(0xFFE2D2B3),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                valueText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Lora',
                  fontFamilyFallback: _kLoraFallback,
                  fontSize: isFirst ? 15.5 : 14,
                  fontWeight: FontWeight.w700,
                  color: isFirst
                      ? const Color(0xFFF2E7D1)
                      : const Color(0xFF2B241B),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                rankLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: _kInterFallback,
                  fontSize: 10,
                  color: isFirst
                      ? const Color(0xFFC9BFA9)
                      : const Color(0xFF52493D),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRankTableHeader() {
    final metricHeader = switch (_category) {
      PeringkatCategory.kuis => 'POIN KUIS',
      PeringkatCategory.permainan => 'POIN GAME',
      PeringkatCategory.api => 'STREAK API',
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'PENJELAJAH (4–10)',
            style: TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: _kInterFallback,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: Color(0xFFC9BFA9),
            ),
          ),
          Text(
            metricHeader,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: _kInterFallback,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: Color(0xFFC9BFA9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRankRow({
    required int rank,
    required _RankItem entry,
    required PeringkatCategory category,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: entry.isMe
            ? const Color(0xFFF2E7D1)
            : const Color(0xFFE2D2B3),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            child: Text(
              '$rank',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: _kInterFallback,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2B241B),
              ),
            ),
          ),
          const SizedBox(width: 8),
          LakonAvatar(
            avatarUrl: entry.avatarUrl,
            initials: entry.initials,
            size: 26,
            backgroundColor: const Color(0xFF3E362C),
            textColor: const Color(0xFFF2E7D1),
            fontSize: 10,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              entry.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: _kInterFallback,
                fontSize: 13,
                fontWeight: entry.isMe ? FontWeight.w700 : FontWeight.w600,
                color: const Color(0xFF2B241B),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _formatValue(entry.value, category),
            style: const TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: _kInterFallback,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2B241B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyLeaderboardState({required bool isLoading}) {
    final categoryName = switch (_category) {
      PeringkatCategory.kuis => 'Kuis',
      PeringkatCategory.permainan => 'Permainan',
      PeringkatCategory.api => 'Api',
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
      decoration: BoxDecoration(
        color: const Color(0xFF342D26),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: const BoxDecoration(
              color: Color(0xFF28221D),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              isLoading ? Icons.hourglass_top_rounded : Icons.leaderboard_outlined,
              color: const Color(0xFFE8C868),
              size: 24,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isLoading
                ? 'Memuat Peringkat $categoryName...'
                : 'Belum Ada Penjelajah di Peringkat $categoryName',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Lora',
              fontFamilyFallback: _kLoraFallback,
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Color(0xFFF3ECE0),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isLoading
                ? 'Mengambil daftar 10 besar terbaru dari server...'
                : 'Belum ada skor tercatat untuk kategori $categoryName. Ketuk Segarkan jika skormu baru saja disimpan.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: _kInterFallback,
              fontSize: 12,
              height: 1.45,
              color: Color(0xFFCBBBA2),
            ),
          ),
          if (!isLoading) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _progress.refreshLeaderboard(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC9AC72),
                foregroundColor: const Color(0xFF231E18),
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text(
                'Muat Ulang Peringkat',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: _kInterFallback,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
