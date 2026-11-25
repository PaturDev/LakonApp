import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/learning_progress_service.dart';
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
  final ValueChanged<bool>? onAnsweringStateChanged;
  final ValueChanged<bool>? onHasActiveProgressChanged;
  final bool isTimerPaused;

  const KuisScreen({
    super.key,
    this.onBackToHome,
    this.onAnsweringStateChanged,
    this.onHasActiveProgressChanged,
    this.isTimerPaused = false,
  });

  @override
  State<KuisScreen> createState() => _KuisScreenState();
}

class _KuisScreenState extends State<KuisScreen> {
  static const String _supabaseTableName = 'kuis';
  static const int _initialQuizSeconds = 300; // 05:00 untuk seluruh kuis
  static const int _maxQuizPoints = 100;

  _QuizStage _stage = _QuizStage.question;
  int _activeTab = 0; // 0 = Kuis, 1 = Papan Peringkat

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
  bool _hasCompletedQuiz = false;
  bool _cameFromResult = false;

  Timer? _timer;
  int _secondsLeft = _initialQuizSeconds;

  bool _lastReportedBlockingAi = false;
  bool _lastReportedActiveProgress = false;
  bool _isConfirmLeaveOpen = false;

  bool get _isActivelyAnsweringQuiz =>
      _stage == _QuizStage.question && _activeTab == 0;

  bool get _hasActiveQuizProgress =>
      _stage == _QuizStage.question &&
      _activeTab == 0 &&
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
    _hasCompletedQuiz = _progress.hasCompletedQuiz;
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
      _hasStartedAnswering = true; // Hilangkan kotak tab Kuis | Papan peringkat
    });
    // Waktu mulai berjalan saat user memencet jawaban dan TIDAK di-reset saat pindah soal
    _startTimerIfNotRunning();
    _notifyAiBlockState();
  }

  Future<void> _handleTabChanged(int tab) async {
    if (tab == _activeTab) return;

    if (tab == 1 && _hasActiveQuizProgress) {
      if (_isConfirmLeaveOpen) return;
      _isConfirmLeaveOpen = true;
      final shouldLeave = await showLeaveQuizConfirmationDialog(
        context,
        destinationLabel: 'Papan Peringkat',
      );
      if (!mounted) return;
      _isConfirmLeaveOpen = false;
      if (!shouldLeave) return;

      _resetTimerForNewQuiz();
      _progress.refreshLeaderboard();
      setState(() {
        _activeTab = 1;
        _cameFromResult = false;
        _currentIndex = 0;
        _selectedOptionIndex = null;
        _hasStartedAnswering = false;
        _userAnswers = List<int?>.filled(_questions.length, null);
      });
      _notifyAiBlockState();
      return;
    }

    if (tab == 1) {
      _progress.refreshLeaderboard();
    }
    setState(() {
      _activeTab = tab;
      if (tab == 0) {
        // Reset soal baru ketika kembali ke tab Kuis dari Papan peringkat
        _cameFromResult = false;
        _currentIndex = 0;
        _selectedOptionIndex = null;
        _hasStartedAnswering = false;
        _userAnswers = List<int?>.filled(_questions.length, null);
      }
    });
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
        _hasCompletedQuiz = true;
        _cameFromResult = false;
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

  /// Dari Hasil Kuis Candi -> diarahkan langsung ke Papan Peringkat
  void _goToLeaderboardFromResult() {
    _resetTimerForNewQuiz();
    _progress.refreshLeaderboard();
    setState(() {
      _currentIndex = 0;
      _selectedOptionIndex = null;
      _hasStartedAnswering = false;
      _cameFromResult = true;
      _activeTab = 1; // Buka tab Papan peringkat
      _stage = _QuizStage.question;
    });
    _notifyAiBlockState();
  }

  void _resetToQuestionStart() {
    _resetTimerForNewQuiz();
    setState(() {
      _activeTab = 0;
      _cameFromResult = false;
      _currentIndex = 0;
      _selectedOptionIndex = null;
      _hasStartedAnswering = false;
      _wrongCount = 0;
      _userAnswers = List<int?>.filled(_questions.length, null);
      _stage = _QuizStage.question;
    });
    _notifyAiBlockState();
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
      if (_activeTab == 1) {
        if (_cameFromResult) {
          setState(() {
            _cameFromResult = false;
            _stage = _QuizStage.result;
          });
          _notifyAiBlockState();
        } else {
          setState(() => _activeTab = 0);
          _notifyAiBlockState();
        }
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
            bottom: false,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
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
          key: ValueKey('question_stage_${_currentIndex}_$_activeTab'),
          question: _questions[_currentIndex],
          currentIndex: _currentIndex,
          totalQuestions: _questions.length,
          activeTab: _activeTab,
          onTabChanged: _handleTabChanged,
          secondsLeft: _secondsLeft,
          selectedOptionIndex: _selectedOptionIndex,
          hasStartedAnswering: _hasStartedAnswering,
          onSelectOption: _handleSelectOption,
          onCheckAnswer: _submitOrNextQuestion,
          onBack: _handleBack,
          userPoints: _userPoints,
          previousUserPoints: _previousUserPoints,
          earnedQuizPoints: _earnedQuizPoints,
          hasCompletedQuiz: _hasCompletedQuiz,
          cameFromResult: _cameFromResult,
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
            widget.onBackToHome?.call();
          },
        );
    }
  }
}
