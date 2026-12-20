import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../services/learning_progress_service.dart';
import 'kuis_shared_widgets.dart';

class KuisResultView extends StatelessWidget {
  final int correctCount;
  final int wrongCount;
  final int totalQuestions;
  final int previousPoints;
  final int newPoints;
  final int earnedQuizPoints;
  final bool isLoggedIn;
  final List<int> wrongQuestionNumbers;
  final List<String> wrongTopics;
  final VoidCallback onGoToLeaderboard;
  final VoidCallback onReviewAnswers;
  final VoidCallback onBackToIntro;

  const KuisResultView({
    super.key,
    required this.correctCount,
    required this.wrongCount,
    required this.totalQuestions,
    required this.previousPoints,
    required this.newPoints,
    required this.earnedQuizPoints,
    this.isLoggedIn = true,
    this.wrongQuestionNumbers = const [],
    this.wrongTopics = const [],
    required this.onGoToLeaderboard,
    required this.onReviewAnswers,
    required this.onBackToIntro,
  });

  String _formatList(List<String> items) {
    if (items.isEmpty) return '';
    if (items.length == 1) return items.first;
    if (items.length == 2) return '${items[0]} dan ${items[1]}';
    final head = items.sublist(0, items.length - 1).join(', ');
    return '$head, dan ${items.last}';
  }

  String _headlineForScore(int percentage) {
    final fullName = LearningProgressService.instance.userName.trim();
    final firstName =
        fullName.isEmpty ? 'Penjelajah' : fullName.split(RegExp(r'\s+')).first;
    if (percentage >= 80) return 'Langkah yang hebat, $firstName!';
    if (percentage >= 50) return 'Usaha yang bagus, $firstName!';
    return 'Terus semangat belajar, $firstName!';
  }

  @override
  Widget build(BuildContext context) {
    final percentage = totalQuestions > 0
        ? ((correctCount / totalQuestions) * 100).round()
        : 0;

    final formattedNewPoints = formatPointNumber(newPoints);
    final currentRank = LearningProgressService.instance.currentRank;
    final rankLabel =
        currentRank > 0 ? 'peringkat #$currentRank' : 'poin tersinkron';
    final wrongNumbersText = _formatList(
      wrongQuestionNumbers.map((n) => n.toString()).toList(),
    );
    final wrongTopicsText = _formatList(wrongTopics);

    final stepTwoText = wrongCount == 0
        ? 'Semua jawabanmu tepat! Pertahankan pemahamanmu tentang sejarah candi.'
        : (wrongNumbersText.isNotEmpty && wrongTopicsText.isNotEmpty
            ? 'Fokus pada soal $wrongNumbersText: $wrongTopicsText.'
            : 'Fokus pada $wrongCount jawaban yang salah agar kamu tahu apa yang perlu dipelajari ulang.');

    final summaryBodyText = wrongCount == 0
        ? '$correctCount dari $totalQuestions jawabanmu benar. Seluruh materi candi pada kuis ini sudah kamu kuasai dengan sangat baik.'
        : (wrongTopicsText.isNotEmpty
            ? '$correctCount dari $totalQuestions jawabanmu benar. Gunakan $wrongCount kekeliruan sebagai petunjuk belajar: $wrongTopicsText, bukan sebagai nilai akhir kemampuanmu.'
            : '$correctCount dari $totalQuestions jawabanmu benar. Gunakan $wrongCount kekeliruan sebagai petunjuk belajar, bukan sebagai nilai akhir kemampuanmu.');

    return Column(
      children: [
        KuisTopHeader(
          title: 'Hasil Kuis Candi',
          subtitle: isLoggedIn
              ? '$totalQuestions pertanyaan selesai · Hasil tersimpan'
              : '$totalQuestions pertanyaan selesai · Mode Tamu',
          onBack: onBackToIntro,
        ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width >= 960
                    ? 1240.0
                    : double.infinity,
              ),
              child: ListView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  MediaQuery.sizeOf(context).width >= 960 ? 32 : 18,
                  6,
                  MediaQuery.sizeOf(context).width >= 960 ? 32 : 18,
                  28,
                ),
                children: [
              const Text(
                'KUIS SELESAI · HASIL AKHIR',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: kInterFallback,
                  fontSize: 10.5,
                  letterSpacing: 0.6,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFC9BFA9),
                ),
              ),
              const SizedBox(height: 20),

              // Lingkaran Trofi Double-Ring (Solid luar + Dashed dalam)
              Center(
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF302B27),
                    border: Border.all(
                      color: const Color(0xFFD6CBB7),
                      width: 1.2,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(7),
                    child: CustomPaint(
                      painter: _DashedCirclePainter(
                        color: const Color(0xFFD6CBB7).withValues(alpha: 0.8),
                        strokeWidth: 1.1,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.emoji_events_outlined,
                          size: 38,
                          color: Color(0xFFD6CBB7),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Skor Utama (Dinamis sesuai hasil kuis)
              Text(
                '$correctCount / $totalQuestions',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Lora',
                  fontFamilyFallback: kLoraFallback,
                  fontSize: 34,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFFEDE4D3),
                ),
              ),
              const SizedBox(height: 6),

              // Subjudul Ucapan
              Text(
                _headlineForScore(percentage),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Lora',
                  fontFamilyFallback: kLoraFallback,
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFFD6CBB7),
                ),
              ),
              const SizedBox(height: 20),

              // 2 Kartu Benar & Salah
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2E7D1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$correctCount benar',
                            style: const TextStyle(
                              fontFamily: 'Lora',
                              fontFamilyFallback: kLoraFallback,
                              fontSize: 21,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2B241B),
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Pemahaman yang kuat',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: kInterFallback,
                              fontSize: 11.5,
                              color: Color(0xFF52493D),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2E7D1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$wrongCount salah',
                            style: const TextStyle(
                              fontFamily: 'Lora',
                              fontFamilyFallback: kLoraFallback,
                              fontSize: 21,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2B241B),
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Kesempatan belajar lagi',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: kInterFallback,
                              fontSize: 11.5,
                              color: Color(0xFF52493D),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                ),
              ),
              const SizedBox(height: 12),

              // Kartu Bonus Penyelesaian Poin
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2E7D1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isLoggedIn
                          ? 'Bonus penyelesaian +$earnedQuizPoints poin'
                          : 'Mode Tamu · Poin tidak ditambahkan (+0)',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2B241B),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          formatPointNumber(previousPoints),
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kInterFallback,
                            fontSize: 14,
                            color: Color(0xFF5A5043),
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: Color(0xFF3A3227),
                        ),
                        const Spacer(),
                        Text(
                          formattedNewPoints,
                          style: const TextStyle(
                            fontFamily: 'Lora',
                            fontFamilyFallback: kLoraFallback,
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2B241B),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isLoggedIn
                          ? 'Bonus sudah masuk, hanya sekali. Membuka hasil atau pembahasan tidak menambah poin.'
                          : 'Kamu belum login akun Google, sehingga poin tidak bertambah setelah mengerjakan soal. Tautkan akun Google untuk menyimpan poin dan masuk Papan Peringkat.',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 11.5,
                        height: 1.45,
                        color: Color(0xFF52493D),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              Text(
                isLoggedIn
                    ? 'Progres pelajaran tetap $correctCount/$totalQuestions ($percentage%). Setelah kuis: $rankLabel dengan $formattedNewPoints poin.'
                    : 'Skor latihan: $correctCount/$totalQuestions ($percentage%). Poin tetap $formattedNewPoints karena akun Google belum tertaut.',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: kInterFallback,
                  fontSize: 11.5,
                  height: 1.45,
                  color: Color(0xFFC9BFA9),
                ),
              ),
              const SizedBox(height: 14),

              // Link "Lihat Peringkat ->"
              Center(
                child: GestureDetector(
                  onTap: onGoToLeaderboard,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      'Lihat Peringkat →',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFEDE4D3),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Kartu "Setelah kuis, lanjutkan belajar"
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2E7D1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Setelah kuis, lanjutkan belajar',
                      style: TextStyle(
                        fontFamily: 'Lora',
                        fontFamilyFallback: kLoraFallback,
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2B241B),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildStepItem(
                      '1',
                      'Tinjau jawaban benar dan salah untuk memahami topik yang sudah kuat.',
                    ),
                    const SizedBox(height: 12),
                    _buildStepItem('2', stepTwoText),
                    const SizedBox(height: 12),
                    _buildStepItem(
                      '3',
                      'Lanjutkan belajar di Jelajah untuk menutup kesenjangan dan meningkatkan skor.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Kartu "RANGKUMAN HASIL"
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2E7D1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'RANGKUMAN HASIL',
                      style: TextStyle(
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
                      '$percentage% jawaban tepat',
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
                      summaryBodyText,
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
              const SizedBox(height: 18),

              // Tombol Utama -> Langsung ke Papan Peringkat
              GestureDetector(
                onTap: onGoToLeaderboard,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  decoration: BoxDecoration(
                    color: const Color(0xFF494035),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Lihat Papan Peringkat',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: kInterFallback,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFF2E7D1),
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: Color(0xFFF2E7D1),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Link tinjau ulang jawaban
              Center(
                child: GestureDetector(
                  onTap: onReviewAnswers,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      'Tinjau $totalQuestions jawaban',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFEDE4D3),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),

              // Link bawah "Lihat semua aktivitas"
              Center(
                child: GestureDetector(
                  onTap: onBackToIntro,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      'Lihat semua aktivitas',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 12,
                        color: Color(0xFFC9BFA9),
                      ),
                    ),
                  ),
                ),
              ),
            ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStepItem(String number, String text) {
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
}

class _DashedCirclePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  const _DashedCirclePainter({
    required this.color,
    this.strokeWidth = 1.1,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: radius,
    );

    const int dashCount = 44;
    const double fullCircle = 2 * math.pi;
    const double step = fullCircle / dashCount;
    const double dashAngle = step * 0.5;

    for (int i = 0; i < dashCount; i++) {
      canvas.drawArc(rect, i * step, dashAngle, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

