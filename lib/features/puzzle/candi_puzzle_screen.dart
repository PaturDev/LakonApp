import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/learning_progress_service.dart';
import '../home/widgets/christmas_hero_effects.dart';
import 'candi_puzzle_data.dart';

const List<String> kLoraFallback = ['Georgia', 'serif'];
const List<String> kInterFallback = ['Roboto', 'sans-serif'];

enum _PuzzleStage {
  selectCandi,
  playing,
  completed,
  timeUp,
}

class CandiPuzzleScreen extends StatefulWidget {
  final String? initialTempleId;
  final bool autoStartInitial;
  final bool isEmbedded;
  final ValueChanged<bool>? onPlayingStateChanged;
  final VoidCallback? onBackToHome;

  const CandiPuzzleScreen({
    super.key,
    this.initialTempleId,
    this.autoStartInitial = false,
    this.isEmbedded = false,
    this.onPlayingStateChanged,
    this.onBackToHome,
  });

  @override
  State<CandiPuzzleScreen> createState() => _CandiPuzzleScreenState();
}

class _CandiPuzzleScreenState extends State<CandiPuzzleScreen>
    with TickerProviderStateMixin {
  static const int _gridSize = 4;
  static const int _totalPieces = _gridSize * _gridSize;
  static const int _initialDurationSeconds = 90; // 01:30

  final _progress = LearningProgressService.instance;
  final _random = math.Random();

  _PuzzleStage _stage = _PuzzleStage.selectCandi;
  late CandiPuzzleLevel _selectedLevel;

  List<int?> _boardSlots = List<int?>.filled(_totalPieces, null);
  List<int> _trayPieces = <int>[];
  int? _selectedPiece;
  int? _shakingSlot;
  bool _isSavingResult = false;
  bool _isLeaveDialogOpen = false;
  int _mistakes = 0;
  int _remainingSeconds = _initialDurationSeconds;
  int _lastEarnedPoints = 0;
  String? _precacheAssetPath;

  Timer? _countdownTimer;
  late final AnimationController _shakeController;
  late final AnimationController _celebrateController;

  @override
  void initState() {
    super.initState();
    _selectedLevel = widget.initialTempleId != null
        ? CandiPuzzleLevel.byId(widget.initialTempleId!)
        : CandiPuzzleLevel.dailyCandiPuzzle();

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _celebrateController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    if (widget.autoStartInitial) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _stage == _PuzzleStage.selectCandi) {
          _startRound();
        }
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ensurePhotoPrecached(_selectedLevel.photoAsset);
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _shakeController.dispose();
    _celebrateController.dispose();
    super.dispose();
  }

  void _ensurePhotoPrecached(String assetPath) {
    if (_precacheAssetPath == assetPath) return;
    _precacheAssetPath = assetPath;
    precacheImage(AssetImage(assetPath), context);
  }

  bool _lastReportedPlaying = false;

  void _notifyPlayingState(bool isPlaying) {
    if (_lastReportedPlaying == isPlaying) return;
    _lastReportedPlaying = isPlaying;
    widget.onPlayingStateChanged?.call(isPlaying);
  }

  void _startRound() {
    _countdownTimer?.cancel();
    _ensurePhotoPrecached(_selectedLevel.photoAsset);

    final pieces = List<int>.generate(_totalPieces, (index) => index);
    _shuffleDistinct(pieces);

    setState(() {
      _stage = _PuzzleStage.playing;
      _boardSlots = List<int?>.filled(_totalPieces, null);
      _trayPieces = pieces;
      _selectedPiece = null;
      _shakingSlot = null;
      _isSavingResult = false;
      _isLeaveDialogOpen = false;
      _mistakes = 0;
      _lastEarnedPoints = 0;
      _remainingSeconds = _initialDurationSeconds;
    });
    _notifyPlayingState(true);

    _celebrateController.reset();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _stage != _PuzzleStage.playing) {
        timer.cancel();
        return;
      }
      if (_isLeaveDialogOpen) return;

      if (_remainingSeconds > 1) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        timer.cancel();
        HapticFeedback.heavyImpact();
        setState(() {
          _remainingSeconds = 0;
          _stage = _PuzzleStage.timeUp;
        });
        _notifyPlayingState(false);
      }
    });
  }

  void _shuffleDistinct(List<int> pieces) {
    pieces.shuffle(_random);
    if (pieces.length > 1 &&
        pieces.first == 0 &&
        pieces.last == pieces.length - 1) {
      final temp = pieces.first;
      pieces[0] = pieces.last;
      pieces[pieces.length - 1] = temp;
    }
  }

  void _backToSelection() {
    _countdownTimer?.cancel();
    setState(() {
      _stage = _PuzzleStage.selectCandi;
      _selectedPiece = null;
      _shakingSlot = null;
      _isLeaveDialogOpen = false;
    });
    _notifyPlayingState(false);
  }

  Future<void> _handleExitRequest() async {
    if (_stage != _PuzzleStage.playing) {
      if (widget.isEmbedded) {
        widget.onBackToHome?.call();
      } else {
        Navigator.of(context).pop();
      }
      return;
    }
    if (_isLeaveDialogOpen) return;

    HapticFeedback.mediumImpact();
    setState(() => _isLeaveDialogOpen = true);
    final shouldLeave = await showLeavePuzzleConfirmationDialog(context);
    if (!mounted) return;
    setState(() => _isLeaveDialogOpen = false);

    if (shouldLeave) {
      _backToSelection();
    }
  }

  void _handlePlacePiece(int pieceIndex, int slotIndex) {
    if (_stage != _PuzzleStage.playing || _boardSlots[slotIndex] != null) {
      return;
    }

    if (pieceIndex == slotIndex) {
      HapticFeedback.mediumImpact();
      setState(() {
        _boardSlots[slotIndex] = pieceIndex;
        _trayPieces.remove(pieceIndex);
        if (_selectedPiece == pieceIndex) {
          _selectedPiece = null;
        }
        _shakingSlot = null;
      });

      if (_trayPieces.isEmpty) {
        _completePuzzle();
      }
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _mistakes++;
        _shakingSlot = slotIndex;
      });
      _shakeController.forward(from: 0);
    }
  }

  int _calculateStars() {
    if (_mistakes <= 1 && _remainingSeconds >= 25) {
      return 3;
    }
    if (_mistakes <= 4 && _remainingSeconds > 0) {
      return 2;
    }
    return 1;
  }

  int _calculateEarnedPoints(int stars) {
    switch (stars) {
      case 3:
        return 50;
      case 2:
        return 35;
      default:
        return 20;
    }
  }

  Future<void> _completePuzzle() async {
    _countdownTimer?.cancel();
    HapticFeedback.mediumImpact();

    final stars = _calculateStars();
    final candidatePoints = _calculateEarnedPoints(stars);
    final elapsedSeconds = (_initialDurationSeconds - _remainingSeconds)
        .clamp(1, _initialDurationSeconds);

    setState(() {
      _stage = _PuzzleStage.completed;
      _isSavingResult = true;
    });
    _notifyPlayingState(false);
    _celebrateController.forward(from: 0);

    final awarded = await _progress.recordPuzzleCompletion(
      templeId: _selectedLevel.id,
      earnedPoints: candidatePoints,
      elapsedSeconds: elapsedSeconds,
      stars: stars,
    );

    if (!mounted) return;
    setState(() {
      _lastEarnedPoints = awarded;
      _isSavingResult = false;
    });
  }

  String _formatClock(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final isCompact = screenSize.width < 380 || screenSize.height < 690;
    final useSafeTop = !widget.isEmbedded || screenSize.width < 760;

    return PopScope(
      canPop: _stage != _PuzzleStage.playing,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleExitRequest();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF2B2621),
        body: SafeArea(
          top: useSafeTop,
          bottom: !widget.isEmbedded,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            reverseDuration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              final slide = Tween<Offset>(
                begin: const Offset(0.0, 0.04),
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
            child: _stage == _PuzzleStage.selectCandi
                ? KeyedSubtree(
                    key: const ValueKey('puzzle_select'),
                    child: _buildSelectionStage(isCompact),
                  )
                : KeyedSubtree(
                    key: ValueKey('puzzle_play_${_selectedLevel.id}'),
                    child: _buildPuzzleStage(screenSize, isCompact),
                  ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // STAGE 1: WAJIB PILIH CANDI TERLEBIH DAHULU
  // ===========================================================================
  Widget _buildSelectionStage(bool isCompact) {
    return ListenableBuilder(
      listenable: _progress,
      builder: (context, _) {
        final isLoggedIn = _progress.isLoggedIn;
        final totalGamePoints = _progress.totalGamePoints;

        final screenW = MediaQuery.sizeOf(context).width;
        final isPc = screenW >= 1060;
        final isTablet = screenW >= 680 && !isPc;
        final gridCols = isPc ? 3 : (isTablet ? 2 : 1);

        Widget buildLevelTile(CandiPuzzleLevel item, {bool inGrid = false}) {
          final isSelected = item.id == _selectedLevel.id;
          final isDone = _progress.isPuzzleCompleted(item.id);
          final isRewarded = _progress.isPuzzleRewarded(item.id);
          return Padding(
            padding: inGrid ? EdgeInsets.zero : const EdgeInsets.only(bottom: 9),
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                _ensurePhotoPrecached(item.photoAsset);
                setState(() => _selectedLevel = item);
              },
              borderRadius: BorderRadius.circular(8),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF473D32)
                      : const Color(0xFF342D26),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.asset(
                        item.photoAsset,
                        width: 58,
                        height: 58,
                        cacheWidth: 180,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 58,
                          height: 58,
                          color: const Color(0xFF26201A),
                          child: const Icon(
                            Icons.image_outlined,
                            color: Color(0xFFD5B87A),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Lora',
                              fontFamilyFallback: kLoraFallback,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFF3ECE0),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.region,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: kInterFallback,
                              fontSize: 11.5,
                              color: Color(0xFFB5A895),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isDone && isRewarded
                                ? 'Poin sudah diklaim'
                                : (isLoggedIn
                                    ? 'Hadiah hingga +50 Poin'
                                    : 'Login untuk klaim poin'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: kInterFallback,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: isDone
                                  ? const Color(0xFFE8C868)
                                  : const Color(0xFFD5B87A),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected
                            ? const Color(0xFFE8C868)
                            : const Color(0xFF28221D),
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check_rounded,
                              size: 15,
                              color: Color(0xFF231E18),
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isPc ? 1400.0 : double.infinity,
            ),
            child: Column(
              children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                isCompact ? 12 : 16,
                isCompact ? 6 : 10,
                isCompact ? 12 : 16,
                6,
              ),
              child: Row(
                children: [
                  if (!widget.isEmbedded || widget.onBackToHome != null) ...[
                    InkWell(
                      onTap: () => widget.onBackToHome != null
                          ? widget.onBackToHome!.call()
                          : Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF383129),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 16,
                          color: Color(0xFFF3ECE0),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF383129),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.extension_outlined,
                        size: 17,
                        color: Color(0xFFE8C868),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Text(
                      widget.isEmbedded ? 'Permainan Puzzle' : 'Pilih Candi Puzzle',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Lora',
                        fontFamilyFallback: kLoraFallback,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFF3ECE0),
                      ),
                    ),
                  ),
                  _StatusPill(
                    icon: Icons.stars_rounded,
                    label: '$totalGamePoints Poin',
                    highlight: isLoggedIn && totalGamePoints > 0,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  isCompact ? 14 : 18,
                  6,
                  isCompact ? 14 : 18,
                  14,
                ),
                children: [
                  ChristmasSnowCap(
                    borderRadius: 8,
                    height: 10,
                    variant: 0,
                    child: Container(
                      padding: EdgeInsets.all(isCompact ? 12 : 14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF3E352B),
                            Color(0xFF302820),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _SummaryMetric(
                              label: 'Total Poin Game',
                              value: '$totalGamePoints',
                              icon: Icons.stars_rounded,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 34,
                            color: const Color(0xFFD6BE8E).withValues(alpha: 0.2),
                          ),
                          const Expanded(
                            child: _SummaryMetric(
                              label: 'Mode',
                              value: '4×4 · 01:30',
                              icon: Icons.timer_outlined,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Pilih Candi Sebelum Memulai',
                    style: TextStyle(
                      fontFamily: 'Lora',
                      fontFamilyFallback: kLoraFallback,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFF3ECE0),
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Susun 16 keping foto candi (4×4) sebelum waktu 01:30 habis.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kInterFallback,
                      fontSize: 11.5,
                      color: Color(0xFFB5A895),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (gridCols > 1)
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: gridCols,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 12,
                        mainAxisExtent: 86,
                      ),
                      itemCount: CandiPuzzleLevel.levels.length,
                      itemBuilder: (_, idx) => buildLevelTile(
                        CandiPuzzleLevel.levels[idx],
                        inGrid: true,
                      ),
                    )
                  else
                    ...CandiPuzzleLevel.levels.map(buildLevelTile),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(
                isCompact ? 14 : 18,
                10,
                isCompact ? 14 : 18,
                isCompact ? 12 : 16,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFF2B2621),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: gridCols > 1 ? 460 : double.infinity,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _startRound,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC9AC72),
                    foregroundColor: const Color(0xFF231E18),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded, size: 20),
                  label: Text(
                    'Mulai Puzzle ${_selectedLevel.name} (01:30)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kInterFallback,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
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

  // ===========================================================================
  // STAGE 2: BERMAIN PUZZLE 4x4 (TANPA INTIP FOTO, TIMER 01:30)
  // ===========================================================================
  Widget _buildPuzzleStage(Size screenSize, bool isCompact) {
    final isDesktop = screenSize.width >= 960;
    final isTablet = screenSize.width >= 680 && !isDesktop;
    final boardMaxSide = isDesktop
        ? math.min(440.0, math.max(290.0, screenSize.height - 170))
        : (isCompact
            ? 248.0
            : (isTablet
                ? math.min(380.0, math.max(260.0, screenSize.height * 0.44))
                : math.min(screenSize.width - 44, 336.0)));
    final placedCount = _totalPieces - _trayPieces.length;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isDesktop ? 1320.0 : 760.0,
        ),
        child: Column(
          children: [
        _buildPlayingTopBar(isCompact),
        Expanded(
          child: isDesktop
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(28, 8, 28, 20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 52,
                        child: Center(
                          child: SizedBox(
                            width: boardMaxSide,
                            height: boardMaxSide,
                            child: _buildPuzzleBoard(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 28),
                      Expanded(
                        flex: 48,
                        child: SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildActiveLevelBanner(false, placedCount),
                              const SizedBox(height: 12),
                              _buildControlsBar(false, placedCount),
                              const SizedBox(height: 16),
                              if (_stage == _PuzzleStage.completed)
                                _buildCompletionCard(false)
                              else if (_stage == _PuzzleStage.timeUp)
                                _buildTimeUpCard(false, placedCount)
                              else
                                _buildPieceTray(false),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    isCompact ? 14 : 18,
                    4,
                    isCompact ? 14 : 18,
                    18,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildActiveLevelBanner(isCompact, placedCount),
                      SizedBox(height: isCompact ? 10 : 12),
                      _buildControlsBar(isCompact, placedCount),
                      SizedBox(height: isCompact ? 10 : 14),
                      Center(
                        child: SizedBox(
                          width: boardMaxSide,
                          height: boardMaxSide,
                          child: _buildPuzzleBoard(),
                        ),
                      ),
                      SizedBox(height: isCompact ? 12 : 16),
                      if (_stage == _PuzzleStage.completed)
                        _buildCompletionCard(isCompact)
                      else if (_stage == _PuzzleStage.timeUp)
                        _buildTimeUpCard(isCompact, placedCount)
                      else
                        _buildPieceTray(isCompact),
                    ],
                  ),
                ),
        ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayingTopBar(bool isCompact) {
    return ListenableBuilder(
      listenable: _progress,
      builder: (context, _) {
        final isLowTime =
            _stage == _PuzzleStage.playing && _remainingSeconds <= 20;
        final totalGamePoints = _progress.totalGamePoints;

        return Padding(
          padding: EdgeInsets.fromLTRB(
            isCompact ? 12 : 16,
            isCompact ? 6 : 10,
            isCompact ? 12 : 16,
            6,
          ),
          child: Row(
            children: [
              InkWell(
                onTap: _handleExitRequest,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF383129),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 16,
                    color: Color(0xFFF3ECE0),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _selectedLevel.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Lora',
                    fontFamilyFallback: kLoraFallback,
                    fontSize: 17.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF3ECE0),
                  ),
                ),
              ),
              _StatusPill(
                icon: Icons.timer_outlined,
                label: _formatClock(_remainingSeconds),
                highlight: isLowTime,
              ),
              const SizedBox(width: 6),
              _StatusPill(
                icon: Icons.stars_rounded,
                label: '$totalGamePoints',
                highlight: _progress.isLoggedIn && totalGamePoints > 0,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActiveLevelBanner(bool isCompact, int placedCount) {
    return Container(
      padding: EdgeInsets.all(isCompact ? 10 : 12),
      decoration: BoxDecoration(
        color: const Color(0xFF383129),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFF2B2621),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(
              Icons.grid_on_rounded,
              size: 18,
              color: Color(0xFFE8C868),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_selectedLevel.region} · $_mistakes salah',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kInterFallback,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFF3ECE0),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$placedCount dari $_totalPieces keping foto terpasang',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kInterFallback,
                    fontSize: 11,
                    color: Color(0xFFB5A895),
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: _handleExitRequest,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF2B2621),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'Ganti',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: kInterFallback,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFE8C868),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlsBar(bool isCompact, int placedCount) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFF383129),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            '$placedCount/16',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: kInterFallback,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFFE8C868),
            ),
          ),
        ),
        const Spacer(),
        _ActionChipButton(
          icon: Icons.refresh_rounded,
          label: 'Acak Ulang',
          compact: isCompact,
          onTap: _startRound,
        ),
      ],
    );
  }

  Widget _buildPuzzleBoard() {
    final isDone = _stage == _PuzzleStage.completed;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: isDone ? const Color(0xFF42392F) : const Color(0xFF383129),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: ColoredBox(
          color: const Color(0xFF14110E),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Opacity(
                opacity: 0.28,
                child: Image.asset(
                  _selectedLevel.photoAsset,
                  fit: BoxFit.cover,
                ),
              ),
              GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: _totalPieces,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _gridSize,
                  mainAxisSpacing: 2.5,
                  crossAxisSpacing: 2.5,
                ),
                itemBuilder: (context, slotIndex) {
                  return _buildBoardSlot(slotIndex);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBoardSlot(int slotIndex) {
    final placedPiece = _boardSlots[slotIndex];

    if (placedPiece != null) {
      return _PhotoPuzzleTile(
        photoAsset: _selectedLevel.photoAsset,
        pieceIndex: placedPiece,
        gridSize: _gridSize,
      );
    }

    final isShaking = _shakingSlot == slotIndex;
    final canInteract = _stage == _PuzzleStage.playing;

    return DragTarget<int>(
      onWillAcceptWithDetails: (_) =>
          canInteract && _boardSlots[slotIndex] == null,
      onAcceptWithDetails: (details) =>
          _handlePlacePiece(details.data, slotIndex),
      builder: (context, candidateData, rejectedData) {
        final isHovered = candidateData.isNotEmpty;
        final canTapPlace = _selectedPiece != null && canInteract;

        final Widget slotBox = InkWell(
          onTap: canTapPlace
              ? () => _handlePlacePiece(_selectedPiece!, slotIndex)
              : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            decoration: BoxDecoration(
              color: isHovered
                  ? const Color(0xFFE8C868).withValues(alpha: 0.28)
                  : (canTapPlace
                      ? const Color(0xFF3A3126).withValues(alpha: 0.56)
                      : const Color(0xFF1A1612).withValues(alpha: 0.36)),
            ),
            child: Center(
              child: Text(
                '${slotIndex + 1}',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: kInterFallback,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFF3ECE0).withValues(
                    alpha: isHovered ? 0.95 : 0.45,
                  ),
                ),
              ),
            ),
          ),
        );

        if (!isShaking) return slotBox;

        return AnimatedBuilder(
          animation: _shakeController,
          builder: (context, child) {
            final offsetX = math.sin(_shakeController.value * math.pi * 6) * 5.0;
            return Transform.translate(
              offset: Offset(offsetX, 0),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFFE57373),
                    width: 1.6,
                  ),
                ),
                child: child,
              ),
            );
          },
          child: slotBox,
        );
      },
    );
  }

  Widget _buildPieceTray(bool isCompact) {
    final tileSize = isCompact ? 46.0 : 54.0;

    return Container(
      padding: EdgeInsets.all(isCompact ? 12 : 14),
      decoration: BoxDecoration(
        color: const Color(0xFF383129),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.touch_app_outlined,
                size: 15,
                color: Color(0xFFD5B87A),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _selectedPiece == null
                      ? 'Seret keping ke papan, atau ketuk keping lalu ketuk kotak'
                      : 'Keping dipilih · Ketuk kotak tujuan di papan',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kInterFallback,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFD8CCB8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Center(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: _trayPieces.map((pieceIndex) {
                final isSelected = _selectedPiece == pieceIndex;
                final tileWidget = Container(
                  width: tileSize,
                  height: tileSize,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: isSelected
                        ? const Color(0xFFC9AC72).withValues(alpha: 0.25)
                        : null,
                  ),
                  child: _PhotoPuzzleTile(
                    photoAsset: _selectedLevel.photoAsset,
                    pieceIndex: pieceIndex,
                    gridSize: _gridSize,
                    borderRadius: BorderRadius.circular(3),
                  ),
                );

                return Draggable<int>(
                  data: pieceIndex,
                  onDragStarted: () {
                    HapticFeedback.selectionClick();
                    if (_selectedPiece != pieceIndex) {
                      setState(() {
                        _selectedPiece = pieceIndex;
                      });
                    }
                  },
                  feedback: Material(
                    color: Colors.transparent,
                    child: Transform.scale(
                      scale: 1.08,
                      child: SizedBox(
                        width: tileSize,
                        height: tileSize,
                        child: _PhotoPuzzleTile(
                          photoAsset: _selectedLevel.photoAsset,
                          pieceIndex: pieceIndex,
                          gridSize: _gridSize,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  childWhenDragging: Opacity(
                    opacity: 0.28,
                    child: tileWidget,
                  ),
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _selectedPiece =
                            _selectedPiece == pieceIndex ? null : pieceIndex;
                      });
                    },
                    child: tileWidget,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeUpCard(bool isCompact, int placedCount) {
    return Container(
      padding: EdgeInsets.all(isCompact ? 14 : 16),
      decoration: BoxDecoration(
        color: const Color(0xFF383129),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.timer_off_outlined,
                size: 22,
                color: Color(0xFFE8B8C0),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Waktu Habis!',
                  style: TextStyle(
                    fontFamily: 'Lora',
                    fontFamilyFallback: kLoraFallback,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF3ECE0),
                  ),
                ),
              ),
              Text(
                '0 Poin',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: kInterFallback,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFE8B8C0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Kamu memasang $placedCount/16 keping dalam 01:30. Coba lagi untuk menyelesaikan puzzle dan meraih Poin Puzzle.',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: kInterFallback,
              fontSize: 12.5,
              height: 1.4,
              color: Color(0xFFE5DAC7),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _backToSelection,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFF3ECE0),
                    backgroundColor: const Color(0xFF2B251F),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                  icon: const Icon(Icons.grid_view_rounded, size: 17),
                  label: const Text(
                    'Pilih Candi Lain',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kInterFallback,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _startRound,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC9AC72),
                    foregroundColor: const Color(0xFF231E18),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                  icon: const Icon(Icons.replay_rounded, size: 17),
                  label: const Text(
                    'Coba Lagi',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kInterFallback,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionCard(bool isCompact) {
    final stars = _calculateStars();
    final isLoggedIn = _progress.isLoggedIn;
    final elapsed = (_initialDurationSeconds - _remainingSeconds)
        .clamp(0, _initialDurationSeconds);

    return ScaleTransition(
      scale: Tween<double>(begin: 0.94, end: 1.0).animate(
        CurvedAnimation(
          parent: _celebrateController,
          curve: Curves.easeOutBack,
        ),
      ),
      child: Container(
        padding: EdgeInsets.all(isCompact ? 14 : 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF3E352B),
              Color(0xFF2F2821),
            ],
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Row(
                  children: List.generate(3, (index) {
                    final active = index < stars;
                    return Padding(
                      padding: const EdgeInsets.only(right: 3),
                      child: Icon(
                        active
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 22,
                        color: active
                            ? const Color(0xFFE8C868)
                            : const Color(0xFF6B5F52),
                      ),
                    );
                  }),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${_selectedLevel.name} Terpasang!',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Lora',
                      fontFamilyFallback: kLoraFallback,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFF3ECE0),
                    ),
                  ),
                ),
                if (!_isSavingResult)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF231E18),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      !isLoggedIn
                          ? 'Login untuk klaim poin'
                          : (_lastEarnedPoints > 0
                              ? '+$_lastEarnedPoints Poin'
                              : 'Sudah Diklaim'),
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFE8C868),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Waktu ${_formatClock(elapsed)} · Salah $_mistakes kali · ${_selectedLevel.era}',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: kInterFallback,
                fontSize: 11.5,
                color: Color(0xFFD5B87A),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _selectedLevel.funFact,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: kInterFallback,
                fontSize: 12.5,
                height: 1.4,
                color: Color(0xFFE5DAC7),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _backToSelection,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFF3ECE0),
                      backgroundColor: const Color(0xFF2B251F),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                    ),
                    icon: const Icon(Icons.grid_view_rounded, size: 17),
                    label: const Text(
                      'Pilih Candi Lain',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _startRound,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC9AC72),
                      foregroundColor: const Color(0xFF231E18),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                    ),
                    icon: const Icon(Icons.replay_rounded, size: 17),
                    label: const Text(
                      'Main Lagi',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Future<bool> showLeavePuzzleConfirmationDialog(
  BuildContext context, {
  String destinationLabel = 'Keluar ke Pilih Candi',
  String title = 'Keluar dari Puzzle?',
  String description =
      'Kamu sedang menyusun puzzle 4×4. Jika keluar sekarang, susunan keping dan timer 01:30 akan diulang dari awal.',
  String continueLabel = 'Lanjutkan Puzzle',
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
          borderRadius: BorderRadius.circular(10),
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
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Lora',
                    fontFamilyFallback: kLoraFallback,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF5EFE6),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  description,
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
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: Text(
                      continueLabel,
                      style: const TextStyle(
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
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: Text(
                      destinationLabel,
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

class _SummaryMetric extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: const Color(0xFFE8C868)),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: kInterFallback,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFFF3ECE0),
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: kInterFallback,
            fontSize: 10,
            color: Color(0xFFB5A895),
          ),
        ),
      ],
    );
  }
}

class _PhotoPuzzleTile extends StatelessWidget {
  final String photoAsset;
  final int pieceIndex;
  final int gridSize;
  final BorderRadius borderRadius;

  const _PhotoPuzzleTile({
    required this.photoAsset,
    required this.pieceIndex,
    required this.gridSize,
    this.borderRadius = BorderRadius.zero,
  });

  @override
  Widget build(BuildContext context) {
    final row = pieceIndex ~/ gridSize;
    final col = pieceIndex % gridSize;

    return ClipRRect(
      borderRadius: borderRadius,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          return ClipRect(
            child: OverflowBox(
              alignment: Alignment.topLeft,
              minWidth: w * gridSize,
              maxWidth: w * gridSize,
              minHeight: h * gridSize,
              maxHeight: h * gridSize,
              child: Transform.translate(
                offset: Offset(-col * w, -row * h),
                child: SizedBox(
                  width: w * gridSize,
                  height: h * gridSize,
                  child: Image.asset(
                    photoAsset,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool highlight;

  const _StatusPill({
    required this.icon,
    required this.label,
    required this.highlight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: highlight ? const Color(0xFF473C31) : const Color(0xFF383129),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: highlight
                ? const Color(0xFFE8C868)
                : const Color(0xFFD5B87A),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: kInterFallback,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFFF3ECE0),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionChipButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool compact;
  final VoidCallback? onTap;

  const _ActionChipButton({
    required this.icon,
    required this.label,
    required this.compact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Opacity(
        opacity: onTap == null ? 0.45 : 1.0,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 12,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF383129),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 15,
                color: const Color(0xFFE8C868),
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: kInterFallback,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFF3ECE0),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
