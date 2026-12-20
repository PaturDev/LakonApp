import 'package:flutter/material.dart';
import '../models/quiz_question.dart';
import 'kuis_shared_widgets.dart';

class KuisQuestionView extends StatelessWidget {
  final QuizQuestion question;
  final int currentIndex;
  final int totalQuestions;
  final int secondsLeft;
  final int? selectedOptionIndex;
  final bool hasStartedAnswering;
  final ValueChanged<int> onSelectOption;
  final VoidCallback onCheckAnswer;
  final VoidCallback onBack;
  final bool showBackButtonOnStart;

  const KuisQuestionView({
    super.key,
    required this.question,
    required this.currentIndex,
    required this.totalQuestions,
    required this.secondsLeft,
    required this.selectedOptionIndex,
    required this.hasStartedAnswering,
    required this.onSelectOption,
    required this.onCheckAnswer,
    required this.onBack,
    this.showBackButtonOnStart = false,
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
    final selectedLetter = selectedOptionIndex != null
        ? String.fromCharCode(65 + selectedOptionIndex!)
        : null;
    final screenW = MediaQuery.sizeOf(context).width;
    final isDesktop = screenW >= 960;
    final maxW = isDesktop ? 1680.0 : double.infinity;

    final Widget questionPromptColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
          height: isDesktop ? 276 : 168,
        ),
        const SizedBox(height: 18),

        Text(
          question.question,
          style: TextStyle(
            fontFamily: 'Lora',
            fontFamilyFallback: kLoraFallback,
            fontSize: isDesktop ? 25 : 23,
            height: 1.28,
            fontWeight: FontWeight.w500,
            color: const Color(0xFFD8BF8A),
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
      ],
    );

    final Widget answerColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...List.generate(question.options.length, (idx) {
          final letter = String.fromCharCode(65 + idx);
          final isSelected = selectedOptionIndex == idx;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => onSelectOption(idx),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF494035)
                        : const Color(0xFF94815B),
                    borderRadius: BorderRadius.circular(6),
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
                                : const Color(0xFF2B241B),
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
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w500,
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
            ),
          );
        }),
        const SizedBox(height: 8),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFBEA674),
            borderRadius: BorderRadius.circular(8),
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
          label: 'Soal Selanjutnya',
          leadingIcon: Icons.arrow_forward_rounded,
          onTap: selectedOptionIndex != null ? onCheckAnswer : null,
        ),
        const SizedBox(height: 12),
      ],
    );

    return Column(
      children: [
        KuisTopHeader(
          title: 'Kuis Candi',
          subtitle: 'Mulai kuis · $totalQuestions pertanyaan',
          showBackButton: showBackButtonOnStart || hasStartedAnswering,
          showHelpButton: true,
          onBack: onBack,
        ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxW),
              child: ListView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  isDesktop ? 32 : 18,
                  6,
                  isDesktop ? 32 : 18,
                  28,
                ),
                children: [
                  if (isDesktop)
                    Row(
                      key: ValueKey('kuis_tab_question_$currentIndex'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 48, child: questionPromptColumn),
                        const SizedBox(width: 24),
                        Expanded(flex: 52, child: answerColumn),
                      ],
                    )
                  else
                    Column(
                      key: ValueKey('kuis_tab_question_$currentIndex'),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        questionPromptColumn,
                        const SizedBox(height: 14),
                        answerColumn,
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
