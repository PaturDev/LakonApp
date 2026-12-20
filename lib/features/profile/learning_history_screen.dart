import 'package:flutter/material.dart';

import '../../services/learning_progress_service.dart';
import '../jelajah/temple_monograph_screen.dart';
import 'achievement_detail_screen.dart';
import 'paspor_theme.dart';

/// Halaman "Paspor · Riwayat belajar" (Daftar materi tuntas & tersisa dari 9 Candi).
class LearningHistoryScreen extends StatelessWidget {
  const LearningHistoryScreen({super.key});

  void _openTempleLesson(BuildContext context, String templeId) {
    final nextSec =
        LearningProgressService.instance.nextUnreadSectionFor(templeId);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TempleMonographScreen(
          initialTempleId: templeId,
          type: nextSec == 'budaya'
              ? MonographType.budaya
              : MonographType.sejarah,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = LearningProgressService.instance;

    return ListenableBuilder(
      listenable: progress,
      builder: (context, _) {
        final completedLessons = progress.completedLessons;
        final remainingLessons = progress.remainingLessons;
        final completedCount = completedLessons.length;
        final remainingCount = remainingLessons.length;
        final totalTargets = LearningProgressService.totalTargets;
        final percent = progress.progressPercent;
        final nextLesson = progress.nextRecommendedLesson;

        return Scaffold(
          backgroundColor: PasporColors.headerDark,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                PasporSubScreenHeader(
                  title: 'Riwayat belajar',
                  subtitle: 'Kembali ke Paspor Candi',
                  onBack: () => Navigator.pop(context),
                ),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: PasporColors.cream,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                    ),
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        22,
                        22,
                        22,
                        28 + MediaQuery.paddingOf(context).bottom,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1120),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(
                            progress.hasCompletedQuiz
                                ? 'RIWAYAT BELAJAR · SETELAH KUIS'
                                : 'RIWAYAT BELAJAR · SEBELUM KUIS',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: kPasporInterFallback,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.7,
                              color: PasporColors.inkDark,
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Identitas & Ringkasan Progres
                          Text(
                            progress.userName,
                            style: const TextStyle(
                              fontFamily: 'Lora',
                              fontFamilyFallback: kPasporLoraFallback,
                              fontSize: 26,
                              fontWeight: FontWeight.w500,
                              color: PasporColors.inkDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '$completedCount / $totalTargets tuntas',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontFamilyFallback: kPasporInterFallback,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: PasporColors.inkDark,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  progress.isLoggedIn
                                      ? '${LearningProgressService.formatPoints(progress.points)} poin${progress.currentRank > 0 ? ' · #${progress.currentRank}' : ''}'
                                      : '${LearningProgressService.formatPoints(progress.points)} poin · Peringkat nonaktif',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontFamilyFallback: kPasporInterFallback,
                                    fontSize: 12.5,
                                    color: PasporColors.inkMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Progres $percent% · ${progress.hasCompletedQuiz ? 'Catatan setelah kuis harian' : 'Catatan sebelum kuis harian'}',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: kPasporInterFallback,
                              fontSize: 12,
                              color: PasporColors.inkMuted,
                            ),
                          ),
                          const SizedBox(height: 26),

                          // Section: X pelajaran yang telah tuntas
                          Text(
                            '$completedCount pelajaran yang telah tuntas',
                            style: const TextStyle(
                              fontFamily: 'Lora',
                              fontFamilyFallback: kPasporLoraFallback,
                              fontSize: 24,
                              fontWeight: FontWeight.w500,
                              color: PasporColors.inkDark,
                            ),
                          ),
                          const SizedBox(height: 18),

                          if (completedLessons.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.42),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: PasporColors.creamBorder,
                                ),
                              ),
                              child: const Text(
                                'Belum ada materi candi yang tuntas dibaca. Pilih salah satu candi di bawah dan baca monografinya hingga selesai agar otomatis tercatat di sini.',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontFamilyFallback: kPasporInterFallback,
                                  fontSize: 12.5,
                                  height: 1.45,
                                  color: PasporColors.inkMuted,
                                ),
                              ),
                            )
                          else
                            ...List.generate(completedLessons.length, (idx) {
                              final lesson = completedLessons[idx];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 22),
                                child: GestureDetector(
                                  onTap: () =>
                                      _openTempleLesson(context, lesson.templeId),
                                  behavior: HitTestBehavior.opaque,
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      PasporNumberCircle(
                                        number: idx + 1,
                                        size: 32,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              lesson.title,
                                              style: const TextStyle(
                                                fontFamily: 'Inter',
                                                fontFamilyFallback:
                                                    kPasporInterFallback,
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: PasporColors.inkDark,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              lesson.subtitle,
                                              style: const TextStyle(
                                                fontFamily: 'Inter',
                                                fontFamilyFallback:
                                                    kPasporInterFallback,
                                                fontSize: 11.5,
                                                color: PasporColors.inkMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(
                                        Icons.check_circle_outline_rounded,
                                        size: 20,
                                        color: PasporColors.goldAccent,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),

                          const SizedBox(height: 12),
                          const Text(
                            'Materi yang sudah selesai dapat dipelajari kembali tanpa menambah jumlah pelajaran tuntas.',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: kPasporInterFallback,
                              fontSize: 12,
                              height: 1.45,
                              color: PasporColors.inkMuted,
                            ),
                          ),

                          if (remainingLessons.isNotEmpty) ...[
                            const SizedBox(height: 26),
                            Text(
                              '$remainingCount PELAJARAN TERSISA',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: kPasporInterFallback,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.7,
                                color: PasporColors.inkDark,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Pilih cerita berikutnya',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: kPasporInterFallback,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: PasporColors.inkDark,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ...remainingLessons.map((lesson) {
                              final partialPercent =
                                  progress.templeReadPercent(lesson.templeId);
                              final nextSec = progress
                                  .nextUnreadSectionFor(lesson.templeId);
                              final nextLabel = nextSec == 'budaya'
                                  ? 'Budaya'
                                  : 'Sejarah';
                              final itemText = partialPercent == 50
                                  ? '${lesson.shortName} · 50% (Sisa $nextLabel)'
                                  : '${lesson.shortName} · ${lesson.durationLabel}';
                              return GestureDetector(
                                onTap: () =>
                                    _openTempleLesson(context, lesson.templeId),
                                behavior: HitTestBehavior.opaque,
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 5),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          itemText,
                                          style: TextStyle(
                                            fontFamily: 'Inter',
                                            fontFamilyFallback:
                                                kPasporInterFallback,
                                            fontSize: 13.5,
                                            fontWeight: partialPercent == 50
                                                ? FontWeight.w600
                                                : FontWeight.w400,
                                            color: partialPercent == 50
                                                ? PasporColors.goldAccent
                                                : PasporColors.inkMuted,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        size: 18,
                                        color: PasporColors.inkSoft,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],

                          const SizedBox(height: 30),

                          // Link: Lihat detail pencapaian
                          Center(
                            child: GestureDetector(
                              onTap: () {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const AchievementDetailScreen(),
                                  ),
                                );
                              },
                              child: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 6),
                                child: Text(
                                  'Lihat detail pencapaian',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontFamilyFallback: kPasporInterFallback,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: PasporColors.inkDark,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Dark Primary CTA Button
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: () => _openTempleLesson(
                                context,
                                nextLesson?.templeId ??
                                    LearningProgressService
                                        .lessons.first.templeId,
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: PasporColors.buttonDark,
                                foregroundColor: PasporColors.creamText,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: Text(
                                      nextLesson != null
                                          ? 'Pilih pelajaran berikutnya'
                                          : 'Tinjau materi candi',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontFamilyFallback:
                                            kPasporInterFallback,
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 18,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
