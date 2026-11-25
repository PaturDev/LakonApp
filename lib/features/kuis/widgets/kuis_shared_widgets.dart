import 'package:flutter/material.dart';
import '../../../services/learning_progress_service.dart';
import '../../auth/login_screen.dart';

const List<String> kLoraFallback = ['Georgia', 'serif'];
const List<String> kInterFallback = ['Roboto', 'sans-serif'];

String formatPointNumber(int points) {
  final str = points.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(str[i]);
  }
  return buffer.toString();
}

class KuisTopHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool showBackButton;
  final bool showHelpButton;
  final bool showShareButton;
  final VoidCallback onBack;

  const KuisTopHeader({
    super.key,
    this.title = 'Kuis Candi',
    required this.subtitle,
    required this.onBack,
    this.showBackButton = true,
    this.showHelpButton = false,
    this.showShareButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
      child: Row(
        children: [
          if (showBackButton) ...[
            GestureDetector(
              onTap: onBack,
              child: Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color(0xFF433C33),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.chevron_left_rounded,
                  color: Color(0xFFD2B77F),
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kInterFallback,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFD8BF8A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kInterFallback,
                    fontSize: 11.5,
                    color: Color(0xFFC5AE81),
                  ),
                ),
              ],
            ),
          ),
          if (showHelpButton)
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Color(0xFF433B31),
                    content: Text(
                      'Pilih salah satu jawaban A/B/C/D lalu ketuk Periksa jawaban.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        color: Color(0xFFF5F1E8),
                      ),
                    ),
                  ),
                );
              },
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFC5AE81),
                    width: 1.2,
                  ),
                ),
                alignment: Alignment.center,
                child: const Text(
                  '?',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kInterFallback,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFC5AE81),
                  ),
                ),
              ),
            ),
          if (showShareButton)
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Color(0xFF433B31),
                    content: Text(
                      'Tautan papan peringkat disalin!',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        color: Color(0xFFF5F1E8),
                      ),
                    ),
                  ),
                );
              },
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(
                  Icons.share_outlined,
                  color: Color(0xFFD8BF8A),
                  size: 20,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class KuisQuestionImage extends StatelessWidget {
  final String imageUrl;
  final String? badgeText;
  final double height;

  const KuisQuestionImage({
    super.key,
    required this.imageUrl,
    this.badgeText,
    this.height = 155,
  });

  @override
  Widget build(BuildContext context) {
    final hasNetworkUrl =
        imageUrl.startsWith('http://') || imageUrl.startsWith('https://');
    final hasAssetPath = imageUrl.startsWith('assets/');
    final screenWidth = MediaQuery.sizeOf(context).width;
    final responsiveHeight = (screenWidth * 0.42).clamp(height, height + 64.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          SizedBox(
            width: double.infinity,
            height: responsiveHeight,
            child: hasNetworkUrl
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Image.asset(
                      'assets/images/home/borobudurbg.jpeg',
                      fit: BoxFit.cover,
                    ),
                  )
                : Image.asset(
                    hasAssetPath
                        ? imageUrl
                        : 'assets/images/home/borobudurbg.jpeg',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: const Color(0xFF494035),
                    ),
                  ),
          ),
          if (badgeText != null && badgeText!.isNotEmpty)
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFCBB17A).withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badgeText!,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kInterFallback,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: Color(0xFF2B241D),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class KuisPrimaryButton extends StatelessWidget {
  final String label;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final VoidCallback? onTap;

  const KuisPrimaryButton({
    super.key,
    required this.label,
    this.leadingIcon,
    this.trailingIcon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: onTap != null ? 1.0 : 0.55,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: const Color(0xFF3E372E),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFF8C7A57),
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leadingIcon != null) ...[
                Icon(leadingIcon, size: 18, color: const Color(0xFFD8BF8A)),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: kInterFallback,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFD8BF8A),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, size: 18, color: const Color(0xFFD8BF8A)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LeaderboardEntry {
  final String initials;
  final String firstName;
  final String displayName;
  final int points;
  final bool isMe;

  const _LeaderboardEntry({
    required this.initials,
    required this.firstName,
    required this.displayName,
    required this.points,
    this.isMe = false,
  });
}

class KuisLeaderboardCard extends StatelessWidget {
  final int userPoints;
  final int previousPoints;
  final int earnedQuizPoints;
  final bool hasCompletedQuiz;

  const KuisLeaderboardCard({
    super.key,
    required this.userPoints,
    this.previousPoints = 1280,
    this.earnedQuizPoints = 0,
    this.hasCompletedQuiz = false,
  });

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

  Widget _buildGuestDisabledView(
    BuildContext context,
    LearningProgressService progress,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Kartu Utama Peringkat Dinonaktifkan
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
          decoration: BoxDecoration(
            color: const Color(0xFFF2E7D1),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFF3E362C),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  color: Color(0xFFE5CFA4),
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Papan Peringkat Dinonaktifkan',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Lora',
                  fontFamilyFallback: kLoraFallback,
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2B241B),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Kamu sedang berada dalam mode Penjelajah Tamu. Tautkan akun Google untuk membuka Arena Pengetahuan, menyimpan poin jelajahmu secara permanen, dan melihat posisimu di papan peringkat.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: kInterFallback,
                  fontSize: 12.5,
                  height: 1.5,
                  color: Color(0xFF52493D),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3D5BC),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.stars_rounded,
                      size: 18,
                      color: Color(0xFF6B5839),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Poin lokalmu saat ini: ${formatPointNumber(progress.points)} poin (otomatis ikut tersimpan saat akun ditautkan).',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: kInterFallback,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF382F24),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const LoginScreen(canPopOnClose: true),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  icon: const Icon(Icons.login_rounded, size: 18),
                  label: const Text(
                    'Tautkan Akun Google',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kInterFallback,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Pratinjau Podium dalam kondisi Disabled / Redup
        Opacity(
          opacity: 0.34,
          child: IgnorePointer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pratinjau Penjelajah Teratas (Terkunci)',
                  style: TextStyle(
                    fontFamily: 'Lora',
                    fontFamilyFallback: kLoraFallback,
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFEDE4D3),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: _buildPodiumColumn(
                        initials: '—',
                        name: 'Terkunci',
                        points: '—',
                        rankLabel: 'Peringkat 2',
                        podiumHeight: 64,
                        isFirst: false,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildPodiumColumn(
                        initials: '—',
                        name: 'Terkunci',
                        points: '—',
                        rankLabel: 'Peringkat 1',
                        podiumHeight: 80,
                        isFirst: true,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildPodiumColumn(
                        initials: '—',
                        name: 'Terkunci',
                        points: '—',
                        rankLabel: 'Peringkat 3',
                        podiumHeight: 58,
                        isFirst: false,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = LearningProgressService.instance;

    return ListenableBuilder(
      listenable: progress,
      builder: (context, _) {
        if (!progress.isLoggedIn) {
          return _buildGuestDisabledView(context, progress);
        }

        final myUid = progress.currentUserId;
        final effectivePoints = progress.points;

        // Murni dari data user nyata di tabel `profiles` Supabase (tanpa user dummy/palsu).
        final allEntries = <_LeaderboardEntry>[
          for (final remote in progress.remoteLeaderboard)
            () {
              final isMe = remote.id == myUid;
              final rawName = (remote.username ?? '').trim();
              final resolvedName = rawName.isNotEmpty
                  ? rawName
                  : (isMe ? progress.userName : 'Penjelajah');
              final first = _firstNameOf(resolvedName);
              final pts = isMe && effectivePoints > remote.xp
                  ? effectivePoints
                  : remote.xp;
              return _LeaderboardEntry(
                initials: _initialsOf(resolvedName),
                firstName: first,
                displayName: isMe ? '$resolvedName · Kamu' : resolvedName,
                points: pts,
                isMe: isMe,
              );
            }(),
        ]..sort((a, b) => b.points.compareTo(a.points));

        if (allEntries.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2E7D1),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: const BoxDecoration(
                        color: Color(0xFF3E362C),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.people_outline_rounded,
                        color: Color(0xFFE5CFA4),
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      '0 Penjelajah di Papan Peringkat',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Lora',
                        fontFamilyFallback: kLoraFallback,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2B241B),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Belum ada akun penjelajah yang tercatat di tabel peringkat Supabase. Muat ulang setelah profil akunmu tersinkron.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 12.5,
                        height: 1.5,
                        color: Color(0xFF52493D),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: () => progress.refreshLeaderboard(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF494035),
                          foregroundColor: const Color(0xFFF2E7D1),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text(
                          'Muat ulang peringkat',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kInterFallback,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }

        final myIndex = allEntries.indexWhere((e) => e.isMe);
        final myRank = myIndex >= 0 ? myIndex + 1 : 0;
        final myEntry = myIndex >= 0 ? allEntries[myIndex] : null;
        final myFirstName = myEntry?.firstName ?? _firstNameOf(progress.userName);
        final myRecordedPoints = myEntry?.points ?? effectivePoints;
        final personAbove = myIndex > 0 ? allEntries[myIndex - 1] : null;
        final diffToAbove = personAbove != null
            ? (personAbove.points - myRecordedPoints).clamp(0, 999999)
            : 0;

        final formattedUserPts = formatPointNumber(myRecordedPoints);
        final formattedPrevPts = formatPointNumber(previousPoints);

        final _LeaderboardEntry? firstPlace =
            allEntries.isNotEmpty ? allEntries[0] : null;
        final _LeaderboardEntry? secondPlace =
            allEntries.length > 1 ? allEntries[1] : null;
        final _LeaderboardEntry? thirdPlace =
            allEntries.length > 2 ? allEntries[2] : null;
        final lowerEntries = allEntries.length > 3
            ? allEntries.sublist(3)
            : const <_LeaderboardEntry>[];

        final step2Text = myRank <= 0
            ? 'Profil akunmu sedang disinkronkan dengan peringkat.'
            : (hasCompletedQuiz
                ? (personAbove != null
                    ? 'Setelah kuis: $myFirstName #$myRank, $formattedUserPts poin. Selisih ${formatPointNumber(diffToAbove)} poin dari ${personAbove.firstName}.'
                    : 'Setelah kuis: $myFirstName #1 dengan $formattedUserPts poin. Posisi puncak tercapai!')
                : (personAbove != null
                    ? 'Temukan namamu: #$myRank dengan $formattedUserPts poin. Selisih ${formatPointNumber(diffToAbove)} poin dari ${personAbove.firstName}.'
                    : 'Temukan namamu: #1 dengan $formattedUserPts poin.'));

        final motivationText = myRank <= 0
            ? 'Selesaikan kuis atau muat ulang peringkat untuk memperbarui posisimu.'
            : (hasCompletedQuiz
                ? (personAbove != null
                    ? 'Selisih ${formatPointNumber(diffToAbove)} poin dari ${personAbove.firstName} di peringkat ${myRank - 1}.\nCatatan setelah kuis · Bonus +$earnedQuizPoints sudah masuk.'
                    : 'Kamu berada di peringkat #1!\nCatatan setelah kuis · Bonus +$earnedQuizPoints sudah masuk.')
                : (personAbove != null
                    ? '${formatPointNumber(diffToAbove)} poin lagi menuju peringkat ${myRank - 1}. Semangat!\nBerdasarkan peringkat terakhir yang tercatat.'
                    : 'Kamu berada di peringkat teratas. Pertahankan!'));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Kartu "Setiap langkah berarti"
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFF2E7D1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Setiap langkah berarti',
                style: TextStyle(
                  fontFamily: 'Lora',
                  fontFamilyFallback: kLoraFallback,
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2B241B),
                ),
              ),
              const SizedBox(height: 12),
              _buildNumberedRule(
                '1',
                'Baca podium dan poin penjelajah di bawah.',
              ),
              const SizedBox(height: 10),
              _buildNumberedRule('2', step2Text),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 2. Judul "Penjelajah teratas" + Chip Jumlah Penjelajah (Tap untuk Refresh)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Flexible(
              child: Text(
                'Penjelajah teratas',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Lora',
                  fontFamilyFallback: kLoraFallback,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFFEDE4D3),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => progress.refreshLeaderboard(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2E7D1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${allEntries.length} Penjelajah',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2B241B),
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Icon(
                      Icons.refresh_rounded,
                      size: 14,
                      color: Color(0xFF2B241B),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // 3. Podium Top 3 (#2, #1, #3) - Aman untuk 1, 2, 3, atau 4+ user
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Opacity(
                opacity: secondPlace != null ? 1.0 : 0.35,
                child: _buildPodiumColumn(
                  initials: secondPlace?.initials ?? '—',
                  name: secondPlace?.firstName ?? 'Kosong',
                  points: secondPlace != null
                      ? formatPointNumber(secondPlace.points)
                      : '—',
                  rankLabel: 'Peringkat 2',
                  podiumHeight: 68,
                  isFirst: false,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildPodiumColumn(
                initials: firstPlace?.initials ?? '—',
                name: firstPlace?.firstName ?? 'Kosong',
                points: firstPlace != null
                    ? formatPointNumber(firstPlace.points)
                    : '—',
                rankLabel: 'Peringkat 1',
                podiumHeight: 84,
                isFirst: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Opacity(
                opacity: thirdPlace != null ? 1.0 : 0.35,
                child: _buildPodiumColumn(
                  initials: thirdPlace?.initials ?? '—',
                  name: thirdPlace?.firstName ?? 'Kosong',
                  points: thirdPlace != null
                      ? formatPointNumber(thirdPlace.points)
                      : '—',
                  rankLabel: 'Peringkat 3',
                  podiumHeight: 62,
                  isFirst: false,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        if (lowerEntries.isNotEmpty) ...[
          // 4. Label Header Kolom PENJELAJAH & POIN
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'PENJELAJAH',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kInterFallback,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: Color(0xFFC9BFA9),
                  ),
                ),
                Text(
                  'POIN',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kInterFallback,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: Color(0xFFC9BFA9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // 5. Daftar Peringkat 4 ke bawah
          ...List.generate(lowerEntries.length, (idx) {
            final entry = lowerEntries[idx];
            final rank = idx + 4;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: entry.isMe
                    ? const Color(0xFFF2E7D1)
                    : const Color(0xFFE2D2B3),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 18,
                    child: Text(
                      '$rank',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2B241B),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 28,
                    child: Text(
                      entry.initials,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF52493D),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entry.displayName,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 13,
                        fontWeight:
                            entry.isMe ? FontWeight.w700 : FontWeight.w600,
                        color: const Color(0xFF2B241B),
                      ),
                    ),
                  ),
                  Text(
                    formatPointNumber(entry.points),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kInterFallback,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2B241B),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 10),
        ],

        // 6. Teks motivasi + ikon tren
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.trending_up_rounded,
                  size: 16,
                  color: Color(0xFF9E9484),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  motivationText,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kInterFallback,
                    fontSize: 11.5,
                    height: 1.48,
                    color: Color(0xFFC9BFA9),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 7. Kartu "SETELAH KUIS / Bonus sudah termasuk"
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFF2E7D1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                hasCompletedQuiz ? 'SETELAH KUIS' : 'MEMBACA PERINGKAT',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: kInterFallback,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: Color(0xFF63594A),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                hasCompletedQuiz
                    ? 'Bonus sudah termasuk'
                    : 'Catatan, bukan posisi langsung',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: kInterFallback,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2B241B),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                myRank <= 0
                    ? 'Peringkat sedang disinkronkan dengan data penjelajah di Supabase.'
                    : (hasCompletedQuiz
                        ? '$formattedPrevPts + $earnedQuizPoints = $formattedUserPts poin. $myFirstName #$myRank${personAbove != null ? '; ${personAbove.firstName} #${myRank - 1} dengan ${formatPointNumber(personAbove.points)}' : ''}. Ini catatan setelah kuis, bukan peringkat langsung.'
                        : 'Daftar ini memakai $formattedUserPts poin dan posisi #$myRank yang terakhir tercatat. Selesaikan kuis untuk mendapatkan tambahan poin.'),
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: kInterFallback,
                  fontSize: 12,
                  height: 1.5,
                  color: Color(0xFF473E32),
                ),
              ),
            ],
          ),
        ),
      ],
    );
      },
    );
  }

  Widget _buildNumberedRule(String number, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFF494035),
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: kInterFallback,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFFF2E7D1),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: kInterFallback,
              fontSize: 12,
              height: 1.48,
              color: Color(0xFF473E32),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPodiumColumn({
    required String initials,
    required String name,
    required String points,
    required String rankLabel,
    required double podiumHeight,
    required bool isFirst,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isFirst) ...[
          const Icon(
            Icons.workspace_premium_outlined,
            size: 22,
            color: Color(0xFFC9BFA9),
          ),
          const SizedBox(height: 6),
        ],
        Container(
          width: isFirst ? 50 : 44,
          height: isFirst ? 50 : 44,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFFE2D2B3),
            shape: BoxShape.circle,
          ),
          child: Text(
            initials,
            style: TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: kInterFallback,
              fontSize: isFirst ? 14 : 13,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF2B241B),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          name,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: kInterFallback,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFFEDE4D3),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          height: podiumHeight,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            gradient: isFirst
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF50483E), Color(0xFF3A332C)],
                  )
                : null,
            color: isFirst ? null : const Color(0xFFE2D2B3),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                points,
                style: TextStyle(
                  fontFamily: 'Lora',
                  fontFamilyFallback: kLoraFallback,
                  fontSize: isFirst ? 18 : 16,
                  fontWeight: FontWeight.w700,
                  color: isFirst
                      ? const Color(0xFFF2E7D1)
                      : const Color(0xFF2B241B),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                rankLabel,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: kInterFallback,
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
}

/// Dialog konfirmasi saat user mencoba meninggalkan halaman kuis yang sedang
/// dikerjakan agar progres jawaban tidak hilang secara tidak sengaja.
/// Mengembalikan `true` jika user yakin keluar, atau `false` jika tetap di kuis.
Future<bool> showLeaveQuizConfirmationDialog(
  BuildContext context, {
  required String destinationLabel,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black.withValues(alpha: 0.68),
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: const Color(0xFF342D26),
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: const Color(0xFFD6BE8E).withValues(alpha: 0.35),
            width: 1.1,
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4F383A),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFD99E9E).withValues(alpha: 0.45),
                      width: 1.1,
                    ),
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    size: 27,
                    color: Color(0xFFE5C483),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Keluar dari Kuis?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Lora',
                    fontFamilyFallback: kLoraFallback,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF5EFE6),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Kamu sedang mengerjakan soal kuis. Jika berpindah ke $destinationLabel sekarang, progres jawaban saat ini akan hilang dan kuis harus diulang dari awal.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kInterFallback,
                    fontSize: 12.5,
                    height: 1.5,
                    color: Color(0xFFD4CCC0),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC9AC72),
                      foregroundColor: const Color(0xFF231E18),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 13.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Lanjutkan Kuis',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: const Color(0xFF2B241E),
                      foregroundColor: const Color(0xFFE8B8C0),
                      side: BorderSide(
                        color: const Color(0xFFD99E9E).withValues(alpha: 0.55),
                        width: 1.0,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      'Keluar ke $destinationLabel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
  return result == true;
}
