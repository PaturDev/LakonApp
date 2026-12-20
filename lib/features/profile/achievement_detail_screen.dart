import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../services/learning_progress_service.dart';
import '../jelajah/temple_monograph_screen.dart';
import 'learning_history_screen.dart';
import 'paspor_theme.dart';

/// Halaman "Paspor · Detail pencapaian" (Target 9 Candi → Penjaga Warisan).
class AchievementDetailScreen extends StatelessWidget {
  const AchievementDetailScreen({super.key});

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
        final completedCount = progress.completedCount;
        final totalTargets = LearningProgressService.totalTargets;
        final remainingLessons = progress.remainingLessons;
        final remainingCount = remainingLessons.length;
        final percent = progress.progressPercent;
        final isUnlocked = progress.isPenjagaWarisanUnlocked;
        final nextLesson = progress.nextRecommendedLesson;
        final remainingWord =
            LearningProgressService.indonesianNumberWord(remainingCount);

        return Scaffold(
          backgroundColor: PasporColors.headerDark,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                PasporSubScreenHeader(
                  title: 'Pencapaian',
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
                          const Text(
                            'PENCAPAIAN · PROGRES BELAJAR',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: kPasporInterFallback,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.7,
                              color: PasporColors.inkDark,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Shield Badge + Title + Status Pill
                          Center(
                            child: Column(
                              children: [
                                _PenjagaShieldBadge(isUnlocked: isUnlocked),
                                const SizedBox(height: 16),
                                const Text(
                                  'Penjaga Warisan',
                                  style: TextStyle(
                                    fontFamily: 'Lora',
                                    fontFamilyFallback: kPasporLoraFallback,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w500,
                                    color: PasporColors.inkDark,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: PasporColors.buttonDark,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    isUnlocked
                                        ? 'Telah diraih · $totalTargets/$totalTargets Tuntas'
                                        : 'Belum diraih · Target',
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontFamilyFallback: kPasporInterFallback,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: PasporColors.creamText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 30),

                          // Progress Bar Block
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Text(
                                  '$completedCount dari $totalTargets pelajaran',
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontFamilyFallback: kPasporInterFallback,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: PasporColors.inkDark,
                                  ),
                                ),
                              ),
                              Text(
                                '$percent%',
                                style: const TextStyle(
                                  fontFamily: 'Lora',
                                  fontFamilyFallback: kPasporLoraFallback,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w500,
                                  color: PasporColors.inkDark,
                                  height: 1.0,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: progress.progressRatio,
                              minHeight: 6,
                              backgroundColor: PasporColors.trackOnCream,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                PasporColors.buttonDark,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            isUnlocked
                                ? '$totalTargets/$totalTargets pelajaran tuntas. Seluruh kisah candi telah kamu selesaikan untuk meraih Penjaga Warisan.'
                                : '$completedCount/$totalTargets pelajaran tuntas. Selesaikan ${remainingWord.toLowerCase()} pelajaran berikut untuk meraih Penjaga Warisan.',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: kPasporInterFallback,
                              fontSize: 12.5,
                              height: 1.45,
                              color: PasporColors.inkMuted,
                            ),
                          ),
                          const SizedBox(height: 28),

                          // Remaining Lessons Section
                          Text(
                            isUnlocked
                                ? 'Semua pelajaran telah tuntas'
                                : '$remainingWord pelajaran tersisa',
                            style: const TextStyle(
                              fontFamily: 'Lora',
                              fontFamilyFallback: kPasporLoraFallback,
                              fontSize: 23,
                              fontWeight: FontWeight.w500,
                              color: PasporColors.inkDark,
                            ),
                          ),
                          const SizedBox(height: 16),

                          if (remainingLessons.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: PasporColors.creamBorder,
                                ),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.verified_outlined,
                                    color: PasporColors.goldAccent,
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Semua 9 materi candi sudah kamu tuntaskan. Kamu dapat meninjau ulang kapan saja di Riwayat belajar.',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontFamilyFallback:
                                            kPasporInterFallback,
                                        fontSize: 12.5,
                                        height: 1.4,
                                        color: PasporColors.inkMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            ...List.generate(remainingLessons.length, (idx) {
                              final lesson = remainingLessons[idx];
                              final partialPercent =
                                  progress.templeReadPercent(lesson.templeId);
                              final nextSection = progress
                                  .nextUnreadSectionFor(lesson.templeId);
                              final nextLabel = nextSection == 'budaya'
                                  ? 'Budaya'
                                  : 'Sejarah';
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 18),
                                child: GestureDetector(
                                  onTap: () =>
                                      _openTempleLesson(context, lesson.templeId),
                                  behavior: HitTestBehavior.opaque,
                                  child: Row(
                                    children: [
                                      PasporNumberCircle(
                                        number: idx + 1,
                                        size: 32,
                                      ),
                                      const SizedBox(width: 14),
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
                                                fontWeight: FontWeight.w500,
                                                color: PasporColors.inkDark,
                                              ),
                                            ),
                                            if (partialPercent == 50) ...[
                                              const SizedBox(height: 2),
                                              Text(
                                                '50% · Sisa $nextLabel',
                                                style: const TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontFamilyFallback:
                                                      kPasporInterFallback,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color:
                                                      PasporColors.goldAccent,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        lesson.durationLabel,
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontFamilyFallback:
                                              kPasporInterFallback,
                                          fontSize: 11.5,
                                          color: PasporColors.inkMuted,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Container(
                                        width: 18,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: PasporColors.goldAccent,
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),

                          const SizedBox(height: 10),
                          Text(
                            'Target: $totalTargets/$totalTargets pelajaran tuntas. Bonus kuis menambah poin, bukan ketuntasan pelajaran.',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: kPasporInterFallback,
                              fontSize: 12,
                              height: 1.45,
                              color: PasporColors.inkMuted,
                            ),
                          ),
                          const SizedBox(height: 22),

                          // Primary Dark CTA Button
                          SizedBox(
                            width: double.infinity,
                            height: 54,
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
                                          ? 'Lanjut: mengenal ${nextLesson.shortName}'
                                          : 'Tinjau kembali materi candi',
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
                                  const SizedBox(width: 10),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 18,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Secondary Links
                          Center(
                            child: Column(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const LearningHistoryScreen(),
                                      ),
                                    );
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 6),
                                    child: Text(
                                      'Lihat riwayat belajar',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontFamilyFallback:
                                            kPasporInterFallback,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: PasporColors.inkDark,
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

class _PenjagaShieldBadge extends StatelessWidget {
  final bool isUnlocked;

  const _PenjagaShieldBadge({required this.isUnlocked});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      height: 112,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size.square(112),
            painter: _DashedShieldRingPainter(
              outerColor: PasporColors.creamBorder,
              dashedColor: PasporColors.goldAccent.withValues(alpha: 0.45),
            ),
          ),
          Icon(
            isUnlocked ? Icons.shield_rounded : Icons.shield_outlined,
            size: 36,
            color: PasporColors.goldAccent,
          ),
          Positioned(
            right: 6,
            bottom: 6,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: isUnlocked
                    ? PasporColors.goldAccent
                    : PasporColors.buttonDark,
                shape: BoxShape.circle,
                border: Border.all(color: PasporColors.cream, width: 2),
              ),
              child: Icon(
                isUnlocked ? Icons.check_rounded : Icons.lock_outline_rounded,
                size: 14,
                color: PasporColors.creamText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedShieldRingPainter extends CustomPainter {
  final Color outerColor;
  final Color dashedColor;

  _DashedShieldRingPainter({
    required this.outerColor,
    required this.dashedColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = (size.width / 2) - 1;
    final innerRadius = outerRadius - 8;

    final outerPaint = Paint()
      ..color = outerColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, outerRadius, outerPaint);

    final dashPaint = Paint()
      ..color = dashedColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    const dashCount = 36;
    const step = (2 * math.pi) / dashCount;
    for (int i = 0; i < dashCount; i++) {
      final start = i * step;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: innerRadius),
        start,
        step * 0.48,
        false,
        dashPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashedShieldRingPainter oldDelegate) =>
      oldDelegate.outerColor != outerColor ||
      oldDelegate.dashedColor != dashedColor;
}
