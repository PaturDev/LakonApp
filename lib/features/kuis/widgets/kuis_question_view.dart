import 'package:flutter/material.dart';
import '../../../services/learning_progress_service.dart';
import '../models/quiz_question.dart';
import 'kuis_shared_widgets.dart';

class KuisQuestionView extends StatelessWidget {
  final QuizQuestion question;
  final int currentIndex;
  final int totalQuestions;
  final int activeTab;
  final ValueChanged<int> onTabChanged;
  final int secondsLeft;
  final int? selectedOptionIndex;
  final bool hasStartedAnswering;
  final ValueChanged<int> onSelectOption;
  final VoidCallback onCheckAnswer;
  final VoidCallback onBack;
  final int userPoints;
  final int previousUserPoints;
  final int earnedQuizPoints;
  final bool hasCompletedQuiz;
  final bool cameFromResult;

  const KuisQuestionView({
    super.key,
    required this.question,
    required this.currentIndex,
    required this.totalQuestions,
    required this.activeTab,
    required this.onTabChanged,
    required this.secondsLeft,
    required this.selectedOptionIndex,
    required this.hasStartedAnswering,
    required this.onSelectOption,
    required this.onCheckAnswer,
    required this.onBack,
    required this.userPoints,
    this.previousUserPoints = 1280,
    this.earnedQuizPoints = 0,
    this.hasCompletedQuiz = false,
    this.cameFromResult = false,
  });

  String _formatTimer(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final displayNumber = currentIndex + 1;
    final progressValue = (displayNumber / totalQuestions).clamp(0.1, 1.0);
    final isLeaderboardTab = activeTab == 1;
    final selectedLetter = selectedOptionIndex != null
        ? String.fromCharCode(65 + selectedOptionIndex!)
        : null;

    return Column(
      children: [
        KuisTopHeader(
          title: isLeaderboardTab ? 'Arena Pengetahuan' : 'Kuis Candi',
          subtitle: isLeaderboardTab
              ? (cameFromResult
                  ? 'Kembali ke Hasil Kuis'
                  : 'Belajar bersama, tumbuh bersama')
              : 'Mulai kuis · $totalQuestions pertanyaan',
          showBackButton: isLeaderboardTab && cameFromResult,
          showHelpButton: !isLeaderboardTab,
          onBack: onBack,
        ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: ListView(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
                children: [
              // Tab Switcher: Kuis | Papan peringkat
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isLeaderboardTab
                      ? const Color(0xFFE2D2B3)
                      : const Color(0xFF9E8A63),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => onTabChanged(0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: activeTab == 0
                                ? const Color(0xFF463E31)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Kuis',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: kInterFallback,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: activeTab == 0
                                  ? const Color(0xFFE6D4AE)
                                  : const Color(0xFF2B241B),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => onTabChanged(1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: activeTab == 1
                                ? const Color(0xFF494035)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          alignment: Alignment.center,
                          child: ListenableBuilder(
                            listenable: LearningProgressService.instance,
                            builder: (context, _) {
                              final locked =
                                  !LearningProgressService.instance.isLoggedIn;
                              final labelColor = activeTab == 1
                                  ? const Color(0xFFF2E7D1)
                                  : const Color(0xFF2E271E);
                              return Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (locked) ...[
                                    Icon(
                                      Icons.lock_outline_rounded,
                                      size: 13,
                                      color: labelColor,
                                    ),
                                    const SizedBox(width: 5),
                                  ],
                                  Flexible(
                                    child: Text(
                                      'Papan peringkat',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontFamilyFallback: kInterFallback,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: labelColor,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (isLeaderboardTab)
                KuisLeaderboardCard(
                  userPoints: userPoints,
                  previousPoints: previousUserPoints,
                  earnedQuizPoints: earnedQuizPoints,
                  hasCompletedQuiz: hasCompletedQuiz,
                )
              else ...[
                // Baris Info Pertanyaan
                Row(
                  children: [
                    Text(
                      'Pertanyaan $displayNumber dari $totalQuestions',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFD8C296),
                      ),
                    ),
                    const Spacer(),
                    if (hasStartedAnswering) ...[
                      const Icon(
                        Icons.timer_outlined,
                        size: 14,
                        color: Color(0xFFC5AE81),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatTimer(secondsLeft),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: kInterFallback,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFC5AE81),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),

                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progressValue,
                    minHeight: 4.5,
                    backgroundColor: const Color(0xFFD2B77F),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF494035),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                KuisQuestionImage(
                  imageUrl: question.imageUrl,
                  badgeText: question.category,
                  height: 155,
                ),
                const SizedBox(height: 18),

                Text(
                  question.question,
                  style: const TextStyle(
                    fontFamily: 'Lora',
                    fontFamilyFallback: kLoraFallback,
                    fontSize: 23,
                    height: 1.28,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFD8BF8A),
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
                    color: const Color(0xFF494035),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    '1  Pilih satu jawaban   /   2  Periksa jawaban',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kInterFallback,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFDCC699),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                ...List.generate(question.options.length, (idx) {
                  final letter = String.fromCharCode(65 + idx);
                  final isSelected = selectedOptionIndex == idx;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GestureDetector(
                      onTap: () => onSelectOption(idx),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF494035)
                              : const Color(0xFF94815B),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF94815B)
                                : Colors.transparent,
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF9A865F)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                letter,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontFamilyFallback: kInterFallback,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected
                                      ? const Color(0xFFE6D4AE)
                                      : const Color(0xFFD8C294),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                question.options[idx],
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontFamilyFallback: kInterFallback,
                                  fontSize: 13.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? const Color(0xFFE6D2A6)
                                      : const Color(0xFF2A231B),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFBEA674),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'STATUS JAWABAN',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: kInterFallback,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: Color(0xFF473D2D),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        selectedLetter != null
                            ? 'Pilihan belum diperiksa'
                            : 'Belum ada pilihan dipilih',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: kInterFallback,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2B241B),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        selectedLetter != null
                            ? '$selectedLetter dipilih, belum diperiksa. Kamu masih dapat mengganti pilihan. Ketuk Periksa jawaban untuk melihat pembahasannya.'
                            : 'Pilih salah satu opsi A, B, C, atau D di atas untuk mulai menjawab.',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: kInterFallback,
                          fontSize: 12,
                          height: 1.5,
                          color: Color(0xFF3A3125),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                KuisPrimaryButton(
                  label: 'Periksa jawaban',
                  leadingIcon: Icons.arrow_forward_rounded,
                  onTap: selectedOptionIndex != null ? onCheckAnswer : null,
                ),
                const SizedBox(height: 12),

              ],
            ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
