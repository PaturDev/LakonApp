import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/learning_progress_service.dart';
import '../auth/login_screen.dart';
import '../jelajah/temple_monograph_screen.dart';
import 'achievement_detail_screen.dart';
import 'learning_history_screen.dart';
import 'paspor_theme.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onOpenQuiz;
  final VoidCallback? onOpenJelajah;
  final VoidCallback? onBack;
  final bool showBackButton;

  const ProfileScreen({
    super.key,
    this.onOpenQuiz,
    this.onOpenJelajah,
    this.onBack,
    this.showBackButton = false,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final LearningProgressService _progress = LearningProgressService.instance;

  @override
  void initState() {
    super.initState();
    _progress.syncWithSupabaseIfLoggedIn();
  }

  void _openTempleLesson(String templeId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TempleMonographScreen(
          initialTempleId: templeId,
          type: MonographType.sejarah,
        ),
      ),
    );
  }

  void _openHistoryScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const LearningHistoryScreen(),
      ),
    );
  }

  void _openAchievementScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AchievementDetailScreen(),
      ),
    );
  }

  Future<void> _sharePassport() async {
    final text = _progress.buildShareSummary();
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Ringkasan Paspor Candi disalin ke clipboard.',
          style: TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: kPasporInterFallback,
            color: PasporColors.creamText,
          ),
        ),
        backgroundColor: PasporColors.headerDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showEditProfileSheet() {
    final nameController = TextEditingController(text: _progress.userName);
    final roleController = TextEditingController(text: _progress.rawUserRole);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: PasporColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            22,
            16,
            22,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: PasporColors.creamBorder,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Ubah profil Paspor Candi',
                style: TextStyle(
                  fontFamily: 'Lora',
                  fontFamilyFallback: kPasporLoraFallback,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: PasporColors.inkDark,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: kPasporInterFallback,
                  color: PasporColors.inkDark,
                ),
                decoration: InputDecoration(
                  labelText: 'Nama penjelajah',
                  labelStyle: const TextStyle(color: PasporColors.inkMuted),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.55),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: PasporColors.creamBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: PasporColors.creamBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: PasporColors.headerDark,
                      width: 1.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: roleController,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: kPasporInterFallback,
                  color: PasporColors.inkDark,
                ),
                decoration: InputDecoration(
                  labelText: 'Gelar tampilan',
                  labelStyle: const TextStyle(color: PasporColors.inkMuted),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.55),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: PasporColors.creamBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: PasporColors.creamBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: PasporColors.headerDark,
                      width: 1.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    _progress.updateProfile(
                      name: nameController.text,
                      role: roleController.text,
                    );
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PasporColors.buttonDark,
                    foregroundColor: PasporColors.creamText,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Simpan perubahan',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kPasporInterFallback,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPassportSettingsSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: PasporColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: PasporColors.creamBorder,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Pengaturan Paspor Candi',
                style: TextStyle(
                  fontFamily: 'Lora',
                  fontFamilyFallback: kPasporLoraFallback,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: PasporColors.inkDark,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: PasporColors.creamBorder),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.auto_stories_outlined,
                      color: PasporColors.headerDark,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Deteksi pembacaan otomatis aktif',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: kPasporInterFallback,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: PasporColors.inkDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Progres tercatat otomatis saat kamu membaca materi Sejarah atau Budaya candi hingga selesai (${_progress.completedCount}/${LearningProgressService.totalTargets} tuntas).',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: kPasporInterFallback,
                              fontSize: 11.5,
                              height: 1.35,
                              color: PasporColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.refresh_rounded,
                  color: PasporColors.inkDark,
                ),
                title: const Text(
                  'Atur ulang progres baca',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kPasporInterFallback,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: PasporColors.inkDark,
                  ),
                ),
                subtitle: const Text(
                  'Mulai kembali dari 0/9 candi',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kPasporInterFallback,
                    fontSize: 11.5,
                    color: PasporColors.inkMuted,
                  ),
                ),
                onTap: () {
                  _progress.resetLocalProgress();
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Progres baca lokal diatur ulang ke 0/9.'),
                      backgroundColor: PasporColors.headerDark,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
              const Divider(color: PasporColors.creamBorder, height: 12),
              if (_progress.isLoggedIn)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.logout_rounded,
                    color: Color(0xFF7B3A2E),
                  ),
                  title: const Text(
                    'Keluar dari akun Google',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kPasporInterFallback,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF7B3A2E),
                    ),
                  ),
                  subtitle: const Text(
                    'Beralih kembali ke mode Penjelajah Tamu',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kPasporInterFallback,
                      fontSize: 11.5,
                      color: PasporColors.inkMuted,
                    ),
                  ),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await _progress.signOutAccount();
                  },
                )
              else
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.login_rounded,
                    color: Color(0xFF3B82F6),
                  ),
                  title: const Text(
                    'Tautkan akun Google',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kPasporInterFallback,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: PasporColors.inkDark,
                    ),
                  ),
                  subtitle: const Text(
                    'Aktifkan Peringkat & simpan progres secara permanen',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kPasporInterFallback,
                      fontSize: 11.5,
                      color: PasporColors.inkMuted,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const LoginScreen(canPopOnClose: true),
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _progress,
      builder: (context, _) {
        final completedCount = _progress.completedCount;
        final totalTargets = LearningProgressService.totalTargets;
        final remainingCount = _progress.remainingCount;
        final percent = _progress.progressPercent;
        final nextLesson = _progress.nextRecommendedLesson;
        final isUnlocked = _progress.isPenjagaWarisanUnlocked;

        return Scaffold(
          backgroundColor: PasporColors.pageDark,
          body: Column(
            children: [
              // 1. Top Header Bar ("Profil" + Settings)
              Container(
                color: PasporColors.headerDark,
                child: SafeArea(
                  bottom: false,
                  child: SizedBox(
                    height: 54,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 40,
                            child: widget.showBackButton
                                ? IconButton(
                                    onPressed: widget.onBack ??
                                        () => Navigator.maybePop(context),
                                    icon: const Icon(
                                      Icons.chevron_left_rounded,
                                      color: PasporColors.creamText,
                                      size: 26,
                                    ),
                                  )
                                : null,
                          ),
                          const Expanded(
                            child: Text(
                              'Profil',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Lora',
                                fontFamilyFallback: kPasporLoraFallback,
                                fontSize: 21,
                                fontWeight: FontWeight.w500,
                                color: PasporColors.creamText,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 40,
                            child: IconButton(
                              onPressed: _showPassportSettingsSheet,
                              tooltip: 'Pengaturan Paspor',
                              icon: const Icon(
                                Icons.tune_rounded,
                                color: PasporColors.creamText,
                                size: 22,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // 2. Scrollable Paspor Body
              Expanded(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Cream Header Band + Overlapping Passport Card
                      Stack(
                        children: [
                          Container(
                            height: 196,
                            width: double.infinity,
                            color: PasporColors.cream,
                          ),
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 580),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(20, 68, 20, 0),
                                child: _buildPassportCard(
                                  completedCount: completedCount,
                                  totalTargets: totalTargets,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 580),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                      const SizedBox(height: 24),

                      // Section: LANGKAH PERJALANANMU
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          'LANGKAH PERJALANANMU',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kPasporInterFallback,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: PasporColors.creamText,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Cream Card: 01, 02, 03 Navigation Steps
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _buildStepsCard(
                          completedCount: completedCount,
                          totalTargets: totalTargets,
                          remainingCount: remainingCount,
                          isUnlocked: isUnlocked,
                          nextLesson: nextLesson,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Cream Card: MAKNA JEJAK BUDAYAMU
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _buildMeaningCard(
                          completedCount: completedCount,
                          percent: percent,
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Dark Card: Jejak perjalanan
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: _buildJourneyCard(
                          completedCount: completedCount,
                          remainingCount: remainingCount,
                          percent: percent,
                          isUnlocked: isUnlocked,
                          nextLesson: nextLesson,
                        ),
                      ),
                      const SizedBox(height: 18),

                      // CTA Button: Bagikan paspor
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Material(
                          color: PasporColors.cream,
                          borderRadius: BorderRadius.circular(18),
                          child: InkWell(
                            onTap: _sharePassport,
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              height: 54,
                              width: double.infinity,
                              alignment: Alignment.center,
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.share_outlined,
                                    size: 19,
                                    color: PasporColors.goldAccent,
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    'Bagikan paspor',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontFamilyFallback: kPasporInterFallback,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: PasporColors.inkDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPassportCard({
    required int completedCount,
    required int totalTargets,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: PasporColors.cream,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Watermark emblem halus di kanan
            Positioned(
              right: -12,
              top: 38,
              child: Opacity(
                opacity: 0.045,
                child: LakonEmblemMark(
                  size: 132,
                  color: PasporColors.goldAccent,
                ),
              ),
            ),

            // Bingkai dalam tipis seperti lembar paspor
            Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: PasporColors.creamBorder,
                  width: 1.0,
                ),
              ),
              child: Column(
                children: [
                  // Header Paspor: Logo LAKON + Nomor Paspor
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          LakonEmblemMark(
                            size: 19,
                            color: PasporColors.inkDark,
                          ),
                          SizedBox(width: 7),
                          Text(
                            'LAKON',
                            style: TextStyle(
                              fontFamily: 'Lora',
                              fontFamilyFallback: kPasporLoraFallback,
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              color: PasporColors.inkDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          _progress.passportLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kPasporInterFallback,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.4,
                            color: PasporColors.inkSoft,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Avatar & Identitas User
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: PasporColors.creamBorder,
                            width: 1.2,
                          ),
                        ),
                        child: Container(
                          decoration: const BoxDecoration(
                            color: PasporColors.avatarBg,
                            shape: BoxShape.circle,
                          ),
                          clipBehavior: Clip.antiAlias,
                          alignment: Alignment.center,
                          child: (_progress.avatarUrl != null &&
                                  _progress.avatarUrl!.startsWith('http'))
                              ? Image.network(
                                  _progress.avatarUrl!,
                                  fit: BoxFit.cover,
                                  width: 60,
                                  height: 60,
                                  errorBuilder: (_, _, _) => Text(
                                    _progress.initials,
                                    style: const TextStyle(
                                      fontFamily: 'Lora',
                                      fontFamilyFallback: kPasporLoraFallback,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w500,
                                      color: PasporColors.inkDark,
                                    ),
                                  ),
                                )
                              : Text(
                                  _progress.initials,
                                  style: const TextStyle(
                                    fontFamily: 'Lora',
                                    fontFamilyFallback: kPasporLoraFallback,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w500,
                                    color: PasporColors.inkDark,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _progress.userName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Lora',
                                fontFamilyFallback: kPasporLoraFallback,
                                fontSize: 23,
                                fontWeight: FontWeight.w500,
                                color: PasporColors.inkDark,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _progress.userRole,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: kPasporInterFallback,
                                fontSize: 12,
                                color: PasporColors.inkMuted,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Wrap(
                              spacing: 12,
                              runSpacing: 4,
                              children: [
                                GestureDetector(
                                  onTap: _showEditProfileSheet,
                                  child: const Text(
                                    'Ubah profil',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontFamilyFallback: kPasporInterFallback,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: PasporColors.inkDark,
                                      decoration: TextDecoration.underline,
                                      decorationColor: PasporColors.inkDark,
                                    ),
                                  ),
                                ),
                                if (!_progress.isLoggedIn)
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const LoginScreen(
                                            canPopOnClose: true,
                                          ),
                                        ),
                                      );
                                    },
                                    child: const Text(
                                      'Tautkan Google',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontFamilyFallback:
                                            kPasporInterFallback,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF2E66C2),
                                        decoration: TextDecoration.underline,
                                        decorationColor: Color(0xFF2E66C2),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // 3 Kolom Statistik: Poin jelajah | Pelajaran tuntas | Peringkat
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildStatColumn(
                          value: LearningProgressService.formatPoints(
                            _progress.points,
                          ),
                          label: 'Poin jelajah',
                        ),
                      ),
                      Expanded(
                        child: _buildStatColumn(
                          value: '$completedCount / $totalTargets',
                          label: 'Pelajaran\ntuntas',
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: _progress.isLoggedIn
                              ? null
                              : () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const LoginScreen(
                                        canPopOnClose: true,
                                      ),
                                    ),
                                  );
                                },
                          behavior: HitTestBehavior.opaque,
                          child: Opacity(
                            opacity: _progress.isLoggedIn ? 1.0 : 0.45,
                            child: _buildStatColumn(
                              value: _progress.isLoggedIn
                                  ? (_progress.currentRank > 0
                                      ? '#${_progress.currentRank}'
                                      : '—')
                                  : 'Nonaktif',
                              label: _progress.isLoggedIn
                                  ? 'Peringkat'
                                  : 'Peringkat\n(Tautkan akun)',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn({
    required String value,
    required String label,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: const TextStyle(
              fontFamily: 'Lora',
              fontFamilyFallback: kPasporLoraFallback,
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: PasporColors.inkDark,
              height: 1.1,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: kPasporInterFallback,
            fontSize: 11,
            height: 1.3,
            color: PasporColors.inkMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildStepsCard({
    required int completedCount,
    required int totalTargets,
    required int remainingCount,
    required bool isUnlocked,
    required TempleLessonMeta? nextLesson,
  }) {
    final step1Sub = completedCount > 0
        ? '$completedCount pelajaran tuntas · Tinjau kembali materi'
        : 'Belum ada yang tuntas · Mulai baca materi candi';

    final step2Sub = isUnlocked
        ? 'Penjaga Warisan · Telah diraih ($totalTargets/$totalTargets)'
        : 'Penjaga Warisan · Terkunci hingga $totalTargets/$totalTargets';

    final step3Sub = nextLesson != null
        ? '$remainingCount pelajaran tersisa · Mulai dari ${nextLesson.shortName}'
        : 'Semua $totalTargets candi telah tuntas · Tinjau kembali';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: PasporColors.cream,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          _buildStepItem(
            number: 1,
            title: 'Riwayat belajar',
            subtitle: step1Sub,
            onTap: _openHistoryScreen,
          ),
          const SizedBox(height: 18),
          _buildStepItem(
            number: 2,
            title: 'Detail pencapaian',
            subtitle: step2Sub,
            onTap: _openAchievementScreen,
          ),
          const SizedBox(height: 18),
          _buildStepItem(
            number: 3,
            title: 'Lanjutkan belajar',
            subtitle: step3Sub,
            onTap: () => _openTempleLesson(
              nextLesson?.templeId ?? LearningProgressService.lessons.first.templeId,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepItem({
    required int number,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          PasporNumberCircle(number: number, size: 32),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kPasporInterFallback,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: PasporColors.inkDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kPasporInterFallback,
                    fontSize: 12,
                    color: PasporColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeaningCard({
    required int completedCount,
    required int percent,
  }) {
    final completedWord =
        LearningProgressService.indonesianNumberWord(completedCount);
    final description = completedCount == 0
        ? 'Sembilan candi menanti untuk dibaca hingga tuntas. Poin dan peringkat mencatat hal berbeda; bonus kuis tidak otomatis membuka Penjaga Warisan atau menambah pelajaran tuntas.'
        : '$completedWord pelajaran tuntas membentuk progres $percent%. Poin dan peringkat mencatat hal berbeda; bonus kuis tidak otomatis membuka Penjaga Warisan atau menambah pelajaran tuntas.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        color: PasporColors.cream,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'MAKNA JEJAK BUDAYAMU',
            style: TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: kPasporInterFallback,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
              color: PasporColors.inkSoft,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Progres dan poin berbeda',
            style: TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: kPasporInterFallback,
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: PasporColors.inkDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: kPasporInterFallback,
              fontSize: 12.5,
              height: 1.48,
              color: PasporColors.inkMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJourneyCard({
    required int completedCount,
    required int remainingCount,
    required int percent,
    required bool isUnlocked,
    required TempleLessonMeta? nextLesson,
  }) {
    final completedHighlights = _progress.recentCompletedHighlights;
    final hasAnyCompleted = completedHighlights.isNotEmpty;
    final displayedTemples = hasAnyCompleted
        ? completedHighlights
        : LearningProgressService.lessons.take(3).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        color: PasporColors.cardDark,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Expanded(
                child: Text(
                  'Jejak perjalanan',
                  style: TextStyle(
                    fontFamily: 'Lora',
                    fontFamilyFallback: kPasporLoraFallback,
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                    color: PasporColors.creamText,
                  ),
                ),
              ),
              GestureDetector(
                onTap: _openHistoryScreen,
                child: const Text(
                  'Lihat semua →',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kPasporInterFallback,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: PasporColors.creamText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            hasAnyCompleted
                ? 'Warisan yang telah kamu kenali.'
                : 'Baca materi candi untuk menandai jejak pertamamu.',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: kPasporInterFallback,
              fontSize: 12.5,
              color: PasporColors.creamMuted,
            ),
          ),
          const SizedBox(height: 20),

          // 3 Lingkaran Pratinjau Candi 3D
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: displayedTemples.map((lesson) {
              final isDone = _progress.isTempleCompleted(lesson.templeId);
              return Expanded(
                child: GestureDetector(
                  onTap: () => _openTempleLesson(lesson.templeId),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Opacity(
                              opacity: isDone ? 1.0 : 0.48,
                              child: Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: PasporColors.circleThumbBg,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: PasporColors.creamMuted
                                        .withValues(alpha: isDone ? 0.75 : 0.35),
                                    width: 1.2,
                                  ),
                                ),
                                padding: const EdgeInsets.all(6),
                                child: Image.asset(
                                  lesson.thumb3dAsset,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.temple_buddhist_outlined,
                                    color: PasporColors.creamMuted,
                                    size: 26,
                                  ),
                                ),
                              ),
                            ),
                            if (!isDone)
                              Positioned(
                                right: -2,
                                bottom: -2,
                                child: Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: PasporColors.pageDark,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: PasporColors.creamMuted
                                          .withValues(alpha: 0.45),
                                      width: 1,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.lock_outline_rounded,
                                    size: 11,
                                    color: PasporColors.creamMuted,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          lesson.shortName,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kPasporInterFallback,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: isDone
                                ? PasporColors.creamText
                                : PasporColors.creamMuted,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          lesson.region,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kPasporInterFallback,
                            fontSize: 11.5,
                            color: PasporColors.creamMuted
                                .withValues(alpha: isDone ? 0.9 : 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 22),

          // Progress bar Menuju Penjaga Warisan
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  isUnlocked
                      ? 'Penjaga Warisan diraih'
                      : 'Menuju Penjaga Warisan',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kPasporInterFallback,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: PasporColors.creamText,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$percent%',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: kPasporInterFallback,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: PasporColors.creamText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: _progress.progressRatio,
              minHeight: 5.5,
              backgroundColor: PasporColors.trackOnDark,
              valueColor: const AlwaysStoppedAnimation<Color>(
                PasporColors.fillOnDark,
              ),
            ),
          ),
          const SizedBox(height: 11),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  isUnlocked
                      ? 'Seluruh 9 candi telah kamu tuntaskan.'
                      : '$remainingCount pelajaran lagi. Teruskan ceritamu.',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kPasporInterFallback,
                    fontSize: 12,
                    color: PasporColors.creamMuted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _openTempleLesson(
                  nextLesson?.templeId ??
                      LearningProgressService.lessons.first.templeId,
                ),
                child: const Text(
                  'Lanjut →',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kPasporInterFallback,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: PasporColors.creamText,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
