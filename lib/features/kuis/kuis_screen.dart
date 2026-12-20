import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/learning_progress_service.dart';
import '../peringkat/peringkat_screen.dart';
import 'models/quiz_question.dart';
import 'widgets/kuis_explanation_view.dart';
import 'widgets/kuis_question_view.dart';
import 'widgets/kuis_result_view.dart';
import 'widgets/kuis_shared_widgets.dart';

enum _QuizStage {
  question,
  explanation,
  result,
}

class KuisScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;
  final VoidCallback? onOpenLeaderboard;
  final ValueChanged<bool>? onAnsweringStateChanged;
  final ValueChanged<bool>? onHasActiveProgressChanged;
  final bool isTimerPaused;
  final bool showBackButtonOnStart;

  const KuisScreen({
    super.key,
    this.onBackToHome,
    this.onOpenLeaderboard,
    this.onAnsweringStateChanged,
    this.onHasActiveProgressChanged,
    this.isTimerPaused = false,
    this.showBackButtonOnStart = false,
  });

  @override
  State<KuisScreen> createState() => _KuisScreenState();
}

class _KuisScreenState extends State<KuisScreen> {
  static const String _supabaseTableName = 'kuis';
  static const int _initialQuizSeconds = 300; // 05:00 untuk seluruh kuis
  static const int _maxQuizPoints = 100;

  _QuizStage _stage = _QuizStage.question;

  late List<QuizQuestion> _questions;
  List<int?> _userAnswers = [];
  int _currentIndex = 0;
  int? _selectedOptionIndex;
  bool _hasStartedAnswering = false;

  final LearningProgressService _progress = LearningProgressService.instance;

  int _previousUserPoints = 1280;
  int _userPoints = 1280;
  int _earnedQuizPoints = 0;
  int _wrongCount = 0;

  Timer? _timer;
  int _secondsLeft = _initialQuizSeconds;

  bool _lastReportedBlockingAi = false;
  bool _lastReportedActiveProgress = false;
  bool _isConfirmLeaveOpen = false;

  bool get _isActivelyAnsweringQuiz => _stage == _QuizStage.question;

  bool get _hasActiveQuizProgress =>
      _stage == _QuizStage.question &&
      (_hasStartedAnswering ||
          _currentIndex > 0 ||
          _userAnswers.any((answer) => answer != null));

  bool get _isTimerEffectivelyPaused =>
      widget.isTimerPaused || _isConfirmLeaveOpen;

  void _notifyAiBlockState() {
    final shouldBlock = _isActivelyAnsweringQuiz;
    if (shouldBlock != _lastReportedBlockingAi) {
      _lastReportedBlockingAi = shouldBlock;
      widget.onAnsweringStateChanged?.call(shouldBlock);
    }

    final hasProgress = _hasActiveQuizProgress;
    if (hasProgress != _lastReportedActiveProgress) {
      _lastReportedActiveProgress = hasProgress;
      widget.onHasActiveProgressChanged?.call(hasProgress);
    }
  }

  @override
  void initState() {
    super.initState();
    _previousUserPoints = _progress.points;
    _userPoints = _progress.points;
    _earnedQuizPoints = _progress.lastQuizPointsEarned;
    _progress.addListener(_syncPointsFromProgress);
    _questions = placeholderQuestions;
    _userAnswers = List<int?>.filled(_questions.length, null);
    _loadQuestionsFromSupabase();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _notifyAiBlockState();
    });
  }

  void _syncPointsFromProgress() {
    if (!mounted) return;
    if (_userPoints != _progress.points) {
      setState(() {
        _userPoints = _progress.points;
      });
    }
  }

  @override
  void dispose() {
    _progress.removeListener(_syncPointsFromProgress);
    _timer?.cancel();
    super.dispose();
  }

  /// Mengambil soal dari Supabase secara background tanpa menahan tampilan (tanpa loading screen).
  Future<void> _loadQuestionsFromSupabase() async {
    try {
      final response = await Supabase.instance.client
          .from(_supabaseTableName)
          .select()
          .order('id', ascending: true)
          .limit(10);

      final list = response as List<dynamic>;
      if (list.isNotEmpty && mounted) {
        setState(() {
          _questions = list
              .map((item) =>
                  QuizQuestion.fromMap(Map<String, dynamic>.from(item)))
              .toList();
          _userAnswers = List<int?>.filled(_questions.length, null);
          _currentIndex = 0;
        });
      }
    } catch (_) {
      // Tabel belum ada di Supabase -> tetap memakai placeholderQuestions
    }
  }

  void _startTimerIfNotRunning() {
    if (_timer != null && _timer!.isActive) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_isTimerEffectivelyPaused) return;
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      } else {
        timer.cancel();
      }
    });
  }

  void _resetTimerForNewQuiz() {
    _timer?.cancel();
    _timer = null;
    _secondsLeft = _initialQuizSeconds;
  }

  void _handleSelectOption(int idx) {
    setState(() {
      _selectedOptionIndex = idx;
      _userAnswers[_currentIndex] = idx;
      _hasStartedAnswering = true;
    });
    // Waktu mulai berjalan saat user memencet jawaban dan TIDAK di-reset saat pindah soal
    _startTimerIfNotRunning();
    _notifyAiBlockState();
  }

  /// Dipanggil saat user menekan tombol di bawah soal:
  /// - Jika belum soal terakhir: simpan jawaban & langsung lanjut ke soal berikutnya (waktu tetap lanjut).
  /// - Jika sudah soal terakhir: hentikan waktu, hitung pengurangan poin, dan masuk ke halaman Koreksian (Pembahasan).
  void _submitOrNextQuestion() {
    if (_selectedOptionIndex == null) return;

    _userAnswers[_currentIndex] = _selectedOptionIndex;

    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex++;
        _selectedOptionIndex = _userAnswers[_currentIndex];
      });
    } else {
      _timer?.cancel();
      int wrong = 0;
      for (int i = 0; i < _questions.length; i++) {
        if (_userAnswers[i] != _questions[i].correctOptionIndex) {
          wrong++;
        }
      }

      final penaltyPerWrong = (_maxQuizPoints / _questions.length).round();
      final calculatedPoints =
          (_maxQuizPoints - (wrong * penaltyPerWrong)).clamp(0, _maxQuizPoints);
      final isLoggedIn = _progress.isLoggedIn;
      final awardedPoints = isLoggedIn ? calculatedPoints : 0;
      final beforeQuizPoints = _progress.points;
      _progress.recordQuizReward(awardedPoints);

      setState(() {
        _wrongCount = wrong;
        _earnedQuizPoints = awardedPoints;
        _previousUserPoints = beforeQuizPoints;
        _userPoints = _progress.points;
        _currentIndex = 0;
        _selectedOptionIndex = _userAnswers[0];
        _stage = _QuizStage.explanation;
      });
      _notifyAiBlockState();
    }
  }

  /// Navigasi di halaman koreksi/pembahasan akhir:
  /// Setelah selesai melihat koreksian soal terakhir -> diarahkan ke Hasil Kuis Budaya (_QuizStage.result).
  void _nextExplanation() {
    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex++;
        _selectedOptionIndex = _userAnswers[_currentIndex];
      });
    } else {
      setState(() {
        _stage = _QuizStage.result;
      });
    }
  }

  /// Dari Hasil Kuis Candi -> diarahkan ke Papan Peringkat di Nav Bawah
  void _goToLeaderboardFromResult() {
    _resetTimerForNewQuiz();
    _progress.refreshLeaderboard();
    if (widget.onOpenLeaderboard != null) {
      widget.onOpenLeaderboard!.call();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PeringkatScreen(showBackButton: true),
      ),
    );
  }

  void _resetToQuestionStart() {
    _resetTimerForNewQuiz();
    setState(() {
      _currentIndex = 0;
      _selectedOptionIndex = null;
      _hasStartedAnswering = false;
      _wrongCount = 0;
      _userAnswers = List<int?>.filled(_questions.length, null);
      _stage = _QuizStage.question;
    });
    _notifyAiBlockState();
  }

  Future<void> _confirmBackToQuizStart() async {
    if (_isConfirmLeaveOpen) return;
    _isConfirmLeaveOpen = true;
    final shouldLeave = await showLeaveQuizConfirmationDialog(
      context,
      destinationLabel: 'Tampilan Awal Kuis',
    );
    if (!mounted) return;
    _isConfirmLeaveOpen = false;
    if (shouldLeave) {
      _resetToQuestionStart();
    }
  }

  void _handleBack() {
    if (_stage == _QuizStage.result) {
      _resetToQuestionStart();
    } else if (_stage == _QuizStage.explanation) {
      if (_currentIndex > 0) {
        setState(() {
          _currentIndex--;
          _selectedOptionIndex = _userAnswers[_currentIndex];
        });
      } else {
        _resetToQuestionStart();
      }
    } else if (_stage == _QuizStage.question) {
      if (_hasActiveQuizProgress) {
        _confirmBackToQuizStart();
      } else if (_currentIndex > 0) {
        setState(() {
          _currentIndex--;
          _selectedOptionIndex = _userAnswers[_currentIndex];
        });
      } else if (widget.onBackToHome != null) {
        widget.onBackToHome!();
      } else if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    } else if (widget.onBackToHome != null) {
      widget.onBackToHome!();
    } else if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF302B27),
      body: DefaultTextStyle.merge(
        style: const TextStyle(fontFamily: 'Inter'),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          color: const Color(0xFF302B27),
          child: SafeArea(
            bottom: _hasActiveQuizProgress,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              reverseDuration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final slide = Tween<Offset>(
                  begin: const Offset(0.0, 0.035),
                  end: Offset.zero,
                ).animate(animation);
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: slide,
                    child: child,
                  ),
                );
              },
              child: _buildCurrentStage(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentStage() {
    switch (_stage) {
      case _QuizStage.question:
        return KuisQuestionView(
          key: const ValueKey('question_stage'),
          question: _questions[_currentIndex],
          currentIndex: _currentIndex,
          totalQuestions: _questions.length,
          secondsLeft: _secondsLeft,
          selectedOptionIndex: _selectedOptionIndex,
          hasStartedAnswering: _hasStartedAnswering,
          onSelectOption: _handleSelectOption,
          onCheckAnswer: _submitOrNextQuestion,
          onBack: _handleBack,
          showBackButtonOnStart: widget.showBackButtonOnStart,
        );
      case _QuizStage.explanation:
        return KuisExplanationView(
          key: ValueKey('explanation_stage_$_currentIndex'),
          question: _questions[_currentIndex],
          currentIndex: _currentIndex,
          totalQuestions: _questions.length,
          selectedOptionIndex: _selectedOptionIndex,
          userPoints: _userPoints,
          earnedQuizPoints: _earnedQuizPoints,
          wrongCount: _wrongCount,
          isLoggedIn: _progress.isLoggedIn,
          onNextQuestion: _nextExplanation,
          onBack: _handleBack,
        );
      case _QuizStage.result:
        final correctCount = _questions.length - _wrongCount;
        final wrongQuestionNumbers = <int>[];
        final wrongTopics = <String>[];
        for (int i = 0; i < _questions.length; i++) {
          if (_userAnswers[i] != _questions[i].correctOptionIndex) {
            wrongQuestionNumbers.add(i + 1);
            final topic = _questions[i].topicName.trim();
            if (topic.isNotEmpty && !wrongTopics.contains(topic)) {
              wrongTopics.add(topic);
            }
          }
        }
        return KuisResultView(
          key: const ValueKey('result_stage'),
          correctCount: correctCount,
          wrongCount: _wrongCount,
          totalQuestions: _questions.length,
          previousPoints: _previousUserPoints,
          newPoints: _userPoints,
          earnedQuizPoints: _earnedQuizPoints,
          isLoggedIn: _progress.isLoggedIn,
          wrongQuestionNumbers: wrongQuestionNumbers,
          wrongTopics: wrongTopics,
          onGoToLeaderboard: _goToLeaderboardFromResult,
          onReviewAnswers: () {
            setState(() {
              _currentIndex = 0;
              _selectedOptionIndex = _userAnswers[0];
              _stage = _QuizStage.explanation;
            });
            _notifyAiBlockState();
          },
          onBackToIntro: () {
            _resetToQuestionStart();
            if (widget.onBackToHome != null) {
              widget.onBackToHome!();
            } else if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        );
    }
  }
}
