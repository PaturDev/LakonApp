import 'package:flutter/material.dart';
import '../models/quiz_question.dart';
import 'kuis_shared_widgets.dart';

class KuisExplanationView extends StatelessWidget {
  final QuizQuestion question;
  final int currentIndex;
  final int totalQuestions;
  final int? selectedOptionIndex;
  final int userPoints;
  final int earnedQuizPoints;
  final int wrongCount;
  final bool isLoggedIn;
  final VoidCallback onNextQuestion;
  final VoidCallback onBack;

  const KuisExplanationView({
    super.key,
    required this.question,
    required this.currentIndex,
    required this.totalQuestions,
    required this.selectedOptionIndex,
    required this.userPoints,
    required this.earnedQuizPoints,
    required this.wrongCount,
    this.isLoggedIn = true,
    required this.onNextQuestion,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final displayNumber = currentIndex + 1;
    final nextNumber = displayNumber + 1;
    final progressValue = (displayNumber / totalQuestions).clamp(0.1, 1.0);
    final isCorrect = selectedOptionIndex == question.correctOptionIndex;

    return Column(
      children: [
        KuisTopHeader(
          subtitle: 'Pembahasan pertanyaan $displayNumber',
          showHelpButton: false,
          onBack: onBack,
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
                  4,
                  MediaQuery.sizeOf(context).width >= 960 ? 32 : 18,
                  28,
                ),
                children: [
              const Text(
                'E · MENGUJI PEMAHAMAN / 12',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: kInterFallback,
                  fontSize: 11,
                  letterSpacing: 0.6,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFFE6E4D8),
                ),
              ),
              const SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Pertanyaan $displayNumber dari $totalQuestions',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFE6E4D8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      isLoggedIn
                          ? 'Poin kuis: +$earnedQuizPoints / 100'
                          : 'Mode Tamu · Poin +0',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFE6E4D8),
                      ),
                    ),
                  ),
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
              const SizedBox(height: 14),

              KuisQuestionImage(
                imageUrl: question.imageUrl,
                height: 130,
              ),
              const SizedBox(height: 14),

              Text(
                question.question,
                style: const TextStyle(
                  fontFamily: 'Lora',
                  fontFamilyFallback: kLoraFallback,
                  fontSize: 21,
                  height: 1.28,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFFD8BF8A),
                ),
              ),
              const SizedBox(height: 12),

              ...List.generate(question.options.length, (idx) {
                final letter = String.fromCharCode(65 + idx);
                final isRightOption = idx == question.correctOptionIndex;
                final isUserWrongChoice =
                    idx == selectedOptionIndex && !isRightOption;

                Color bgColor = const Color(0xFF94815B);
                Color textColor = const Color(0xFF2B241B);
                if (isRightOption) {
                  bgColor = const Color(0xFF475C3E);
                  textColor = const Color(0xFFF6F3EA);
                } else if (isUserWrongChoice) {
                  bgColor = const Color(0xFF704037);
                  textColor = const Color(0xFFF6F3EA);
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '$letter · ${question.options[idx]}',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: kInterFallback,
                              fontSize: 13,
                              fontWeight: isRightOption
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: textColor,
                            ),
                          ),
                        ),
                        if (isRightOption)
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 18,
                            color: Colors.white,
                          )
                        else if (isUserWrongChoice)
                          const Icon(
                            Icons.cancel_outlined,
                            size: 18,
                            color: Colors.white70,
                          ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFBEA674),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCorrect ? 'Tepat sekali!' : 'Kurang tepat!',
                      style: const TextStyle(
                        fontFamily: 'Lora',
                        fontFamilyFallback: kLoraFallback,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2B241B),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      question.explanation,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 12,
                        height: 1.5,
                        color: Color(0xFF3A3125),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      question.source,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF473D2D),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      displayNumber < totalQuestions
                          ? 'Ingat lokasinya, pahami sejarahnya, lalu lanjutkan ke pembahasan $nextNumber.'
                          : 'Ingat lokasinya, pahami sejarahnya, lalu selesaikan kuis ini.',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 11.5,
                        color: Color(0xFF3A3125),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF494035),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'MENGAPA JAWABAN INI TEPAT',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: Color(0xFFC5AE81),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      question.whyCorrectTitle,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFE6D4AE),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      question.whyCorrectBody,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 12,
                        height: 1.5,
                        color: Color(0xFFD2C4A8),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              KuisPrimaryButton(
                label: displayNumber < totalQuestions
                    ? 'Lanjut ke pembahasan $nextNumber'
                    : 'Lihat Hasil Kuis',
                trailingIcon: Icons.arrow_forward_rounded,
                onTap: onNextQuestion,
              ),
              const SizedBox(height: 12),

            ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
