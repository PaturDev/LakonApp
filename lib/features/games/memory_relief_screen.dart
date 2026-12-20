import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/learning_progress_service.dart';
import '../home/widgets/christmas_hero_effects.dart';
import '../puzzle/candi_puzzle_screen.dart'
    show kInterFallback, kLoraFallback, showLeavePuzzleConfirmationDialog;
import 'memory_relief_data.dart';

enum _MemoryStage {
  selectDeck,
  peeking,
  playing,
  completed,
  timeUp,
}

class _BoardCard {
  final int slotUid;
  final MemoryCardItem item;

  const _BoardCard({
    required this.slotUid,
    required this.item,
  });
}

class MemoryReliefScreen extends StatefulWidget {
  final VoidCallback? onBackToHub;
  final ValueChanged<bool>? onPlayingStateChanged;

  const MemoryReliefScreen({
    super.key,
    this.onBackToHub,
    this.onPlayingStateChanged,
  });

  @override
  State<MemoryReliefScreen> createState() => _MemoryReliefScreenState();
}

class _MemoryReliefScreenState extends State<MemoryReliefScreen> {
  final _progress = LearningProgressService.instance;
  final _random = math.Random();

  _MemoryStage _stage = _MemoryStage.selectDeck;
  MemoryDeck _selectedDeck = MemoryDeck.decks.first;
  List<_BoardCard> _cards = const [];
  final Set<String> _matchedPairIds = <String>{};

  int? _firstFlippedIndex;
  int? _secondFlippedIndex;
  bool _isCheckingPair = false;
  int _roundToken = 0;

  int _moves = 0;
  int _mistakes = 0;
  int _remainingSeconds = 75;
  int _lastEarnedXp = 0;
  bool _isSaving = false;
  bool _isLeaveDialogOpen = false;
  MemoryCardItem? _lastMatchedItem;

  Timer? _countdownTimer;
  Timer? _peekTimer;
  bool _lastReportedPlaying = false;

  @override
  void initState() {
    super.initState();
    _progress.ensureGameProgressLoaded();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final deck in MemoryDeck.decks) {
      precacheImage(AssetImage(deck.previewAsset), context);
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _peekTimer?.cancel();
    super.dispose();
  }

  void _notifyPlaying(bool isPlaying) {
    if (_lastReportedPlaying == isPlaying) return;
    _lastReportedPlaying = isPlaying;
    widget.onPlayingStateChanged?.call(isPlaying);
  }

  bool get _isRoundActive =>
      _stage == _MemoryStage.peeking || _stage == _MemoryStage.playing;

  void _startRound() {
    _countdownTimer?.cancel();
    _peekTimer?.cancel();
    _roundToken++;
    final currentToken = _roundToken;

    final rawList = <_BoardCard>[];
    var uid = 0;
    for (final pair in _selectedDeck.pairs) {
      if (mounted) {
        precacheImage(AssetImage(pair.imageAsset), context);
      }
      rawList.add(_BoardCard(slotUid: uid++, item: pair));
      rawList.add(_BoardCard(slotUid: uid++, item: pair));
    }
    rawList.shuffle(_random);

    setState(() {
      _cards = rawList;
      _matchedPairIds.clear();
      _firstFlippedIndex = null;
      _secondFlippedIndex = null;
      _isCheckingPair = false;
      _moves = 0;
      _mistakes = 0;
      _remainingSeconds = _selectedDeck.durationSeconds;
      _lastEarnedXp = 0;
      _isSaving = false;
      _isLeaveDialogOpen = false;
      _lastMatchedItem = null;
      _stage = _MemoryStage.peeking;
    });
    _notifyPlaying(true);

    // Pratinjau singkat 2,2 detik agar pemain bisa menghafal letak awal kartu.
    _peekTimer = Timer(const Duration(milliseconds: 2200), () {
      if (!mounted || currentToken != _roundToken) return;
      if (_stage != _MemoryStage.peeking) return;
      setState(() {
        _stage = _MemoryStage.playing;
      });
      _startCountdown(currentToken);
    });
  }

  void _startCountdown(int roundToken) {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted ||
          roundToken != _roundToken ||
          _stage != _MemoryStage.playing) {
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
          _stage = _MemoryStage.timeUp;
        });
        _notifyPlaying(false);
      }
    });
  }

  void _backToDeckSelect() {
    _countdownTimer?.cancel();
    _peekTimer?.cancel();
    _roundToken++;
    setState(() {
      _stage = _MemoryStage.selectDeck;
      _firstFlippedIndex = null;
      _secondFlippedIndex = null;
      _isCheckingPair = false;
      _isLeaveDialogOpen = false;
    });
    _notifyPlaying(false);
  }

  Future<void> _handleExitRequest() async {
    if (!_isRoundActive) {
      if (widget.onBackToHub != null) {
        widget.onBackToHub!.call();
      } else {
        Navigator.of(context).pop();
      }
      return;
    }
    if (_isLeaveDialogOpen) return;

    HapticFeedback.mediumImpact();
    setState(() => _isLeaveDialogOpen = true);
    final leave = await showLeavePuzzleConfirmationDialog(
      context,
      destinationLabel: 'Kembali ke Pilih Dek',
      title: 'Keluar dari Permainan?',
      description:
          'Ronde Memory Candi sedang berjalan. Jika keluar sekarang, progres pasangan kartu dan waktu akan diulang.',
      continueLabel: 'Lanjutkan Bermain',
    );
    if (!mounted) return;
    setState(() => _isLeaveDialogOpen = false);
    if (leave) {
      _backToDeckSelect();
    }
  }

  void _handleCardTap(int index) {
    if (_stage != _MemoryStage.playing) return;
    if (_isCheckingPair) return;
    final tapped = _cards[index];
    if (_matchedPairIds.contains(tapped.item.id)) return;
    if (_firstFlippedIndex == index) return;

    HapticFeedback.selectionClick();

    if (_firstFlippedIndex == null) {
      setState(() {
        _firstFlippedIndex = index;
      });
      return;
    }

    final firstIdx = _firstFlippedIndex!;
    final firstCard = _cards[firstIdx];
    final roundToken = _roundToken;

    setState(() {
      _secondFlippedIndex = index;
      _moves++;
    });

    if (firstCard.item.id == tapped.item.id) {
      HapticFeedback.lightImpact();
      setState(() {
        _matchedPairIds.add(tapped.item.id);
        _lastMatchedItem = tapped.item;
        _firstFlippedIndex = null;
        _secondFlippedIndex = null;
      });
      if (_matchedPairIds.length == _selectedDeck.pairs.length) {
        _completeRound();
      }
    } else {
      setState(() {
        _mistakes++;
        _isCheckingPair = true;
      });
      Future.delayed(const Duration(milliseconds: 1050), () {
        if (!mounted ||
            roundToken != _roundToken ||
            _stage != _MemoryStage.playing) {
          return;
        }
        setState(() {
          _firstFlippedIndex = null;
          _secondFlippedIndex = null;
          _isCheckingPair = false;
        });
      });
    }
  }

  int _calculateStars() {
    if (_mistakes <= 3 && _remainingSeconds >= 25) return 3;
    if (_mistakes <= 7 && _remainingSeconds >= 8) return 2;
    return 1;
  }

  int _calculateRewardXp() {
    final stars = _calculateStars();
    if (stars == 3) return _selectedDeck.maxRewardXp;
    if (stars == 2) return (_selectedDeck.maxRewardXp - 5).clamp(15, 40);
    return 15;
  }

  Future<void> _completeRound() async {
    _countdownTimer?.cancel();
    HapticFeedback.heavyImpact();
    final earned = _calculateRewardXp();

    setState(() {
      _stage = _MemoryStage.completed;
      _isSaving = true;
      _lastEarnedXp = 0;
    });
    _notifyPlaying(false);

    final awarded = await _progress.recordMemoryDeckCompletion(
      deckId: _selectedDeck.id,
      earnedPoints: earned,
    );
    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _lastEarnedXp = awarded;
    });
  }

  String _formatClock(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final isCompact = screenSize.width < 375;

    return PopScope(
      canPop: !_isRoundActive,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _isRoundActive) {
          _handleExitRequest();
        }
      },
      child: Material(
        color: const Color(0xFF2B2621),
        child: SafeArea(
          bottom: false,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: _stage == _MemoryStage.selectDeck
                ? _buildSelectDeckStage(screenSize, isCompact)
                : _buildBoardStage(screenSize, isCompact),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectDeckStage(Size screenSize, bool isCompact) {
    final isDesktop = screenSize.width >= 820;

    return ListenableBuilder(
      key: const ValueKey('memory_select'),
      listenable: _progress,
      builder: (context, _) {
        final totalGamePoints = _progress.totalGamePoints;
        final isLoggedIn = _progress.isLoggedIn;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    isCompact ? 14 : 18,
                    isCompact ? 10 : 14,
                    isCompact ? 14 : 18,
                    8,
                  ),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => widget.onBackToHub != null
                            ? widget.onBackToHub!.call()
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
                      const Expanded(
                        child: Text(
                          'Memory Candi Nusantara',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Lora',
                            fontFamilyFallback: kLoraFallback,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFF3ECE0),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF383129),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.stars_rounded,
                              size: 14,
                              color: Color(0xFFD5B87A),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$totalGamePoints Poin',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: kInterFallback,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFF3ECE0),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    physics: const ClampingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      isCompact ? 14 : 18,
                      6,
                      isCompact ? 14 : 18,
                      16,
                    ),
                    children: [
                      ChristmasSnowCap(
                        borderRadius: 8,
                        height: 10,
                        variant: 2,
                        child: Container(
                          padding: EdgeInsets.all(isCompact ? 12 : 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF342D26),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _DeckMetric(
                                  label: 'Pilihan Dek',
                                  value: '${MemoryDeck.decks.length} Dek',
                                  icon: Icons.style_outlined,
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 32,
                                color: const Color(0xFF4C4034),
                              ),
                              const Expanded(
                                child: _DeckMetric(
                                  label: 'Hadiah',
                                  value: '+30–40 Poin',
                                  icon: Icons.workspace_premium_outlined,
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 32,
                                color: const Color(0xFF4C4034),
                              ),
                              const Expanded(
                                child: _DeckMetric(
                                  label: 'Intip Awal',
                                  value: '2,2 dtk',
                                  icon: Icons.visibility_outlined,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Pilih Dek Kartu Candi',
                        style: TextStyle(
                          fontFamily: 'Lora',
                          fontFamilyFallback: kLoraFallback,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFF3ECE0),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Balik dua kartu bergantian untuk mencocokkan pasangan foto lanskap candi atau siluet 3D.',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: kInterFallback,
                          fontSize: 12,
                          color: Color(0xFFB5A895),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: List.generate(MemoryDeck.decks.length, (i) {
                            final deck = MemoryDeck.decks[i];
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: i < MemoryDeck.decks.length - 1
                                      ? 12
                                      : 0,
                                ),
                                child: _buildDeckCard(
                                  deck: deck,
                                  isLoggedIn: isLoggedIn,
                                  vertical: true,
                                ),
                              ),
                            );
                          }),
                        )
                      else
                        ...MemoryDeck.decks.map(
                          (deck) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _buildDeckCard(
                              deck: deck,
                              isLoggedIn: isLoggedIn,
                              vertical: false,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.fromLTRB(
                    isCompact ? 14 : 18,
                    10,
                    isCompact ? 14 : 18,
                    isCompact ? 14 : 16,
                  ),
                  decoration: const BoxDecoration(
                    color: Color(0xFF2B2621),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isDesktop ? 460 : double.infinity,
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
                            'Mulai ${_selectedDeck.title} (${_formatClock(_selectedDeck.durationSeconds)})',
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

  Widget _buildDeckCard({
    required MemoryDeck deck,
    required bool isLoggedIn,
    required bool vertical,
  }) {
    final isSelected = deck.id == _selectedDeck.id;
    final isDone = _progress.isMemoryDeckCompleted(deck.id);
    final isRewarded = _progress.isMemoryDeckRewarded(deck.id);

    final badgeText = isDone && isRewarded
        ? 'Poin sudah diklaim'
        : (isDone
            ? 'Pernah dimainkan'
            : (isLoggedIn
                ? 'Hingga +${deck.maxRewardXp} Poin'
                : 'Login untuk klaim poin'));

    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedDeck = deck);
      },
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF453B30)
              : const Color(0xFF342D26),
          borderRadius: BorderRadius.circular(8),
        ),
        child: vertical
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.asset(
                        deck.previewAsset,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          deck.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Lora',
                            fontFamilyFallback: kLoraFallback,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFF3ECE0),
                          ),
                        ),
                      ),
                      _SelectionDot(selected: isSelected),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    deck.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kInterFallback,
                      fontSize: 11.5,
                      height: 1.4,
                      color: Color(0xFFB5A895),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    badgeText,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kInterFallback,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isDone
                          ? const Color(0xFFD5B87A)
                          : const Color(0xFFCBBBA2),
                    ),
                  ),
                ],
              )
            : Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.asset(
                      deck.previewAsset,
                      width: 60,
                      height: 60,
                      cacheWidth: 180,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          deck.title,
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
                          deck.subtitle,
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
                          badgeText,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kInterFallback,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: isDone
                                ? const Color(0xFFD5B87A)
                                : const Color(0xFFCBBBA2),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _SelectionDot(selected: isSelected),
                ],
              ),
      ),
    );
  }

  Widget _buildBoardStage(Size screenSize, bool isCompact) {
    final isWide = screenSize.width >= 820;
    final hPad = isWide ? 24.0 : (isCompact ? 12.0 : 16.0);
    final isLowTime =
        _stage == _MemoryStage.playing && _remainingSeconds <= 15;

    return Center(
      key: ValueKey('memory_board_${_selectedDeck.id}'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: Padding(
          padding: EdgeInsets.fromLTRB(hPad, isCompact ? 8 : 12, hPad, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header saat bermain
              Row(
                children: [
                  InkWell(
                    onTap: _handleExitRequest,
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
                  Expanded(
                    child: Text(
                      _selectedDeck.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Lora',
                        fontFamilyFallback: kLoraFallback,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFF3ECE0),
                      ),
                    ),
                  ),
                  _InfoChip(
                    icon: Icons.timer_outlined,
                    label: _formatClock(_remainingSeconds),
                    alert: isLowTime,
                  ),
                  const SizedBox(width: 6),
                  _InfoChip(
                    icon: Icons.touch_app_outlined,
                    label: '$_moves',
                    alert: false,
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Status bar: Pasangan + tombol Acak Ulang
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF342D26),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _stage == _MemoryStage.peeking
                          ? 'Hafalkan posisi kartu...'
                          : 'Pasangan ${_matchedPairIds.length}/${_selectedDeck.pairs.length}',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFD5B87A),
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (_isRoundActive)
                    InkWell(
                      onTap: _startRound,
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF342D26),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.refresh_rounded,
                              size: 14,
                              color: Color(0xFFD5B87A),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Ulangi',
                              style: TextStyle(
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
                ],
              ),
              const SizedBox(height: 10),

              if (isWide)
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 6,
                        child: _buildFittedCardGrid(),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        flex: 4,
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildArtifactFactStrip(),
                              const SizedBox(height: 12),
                              if (_stage == _MemoryStage.completed)
                                _buildOutcomeCard(won: true)
                              else if (_stage == _MemoryStage.timeUp)
                                _buildOutcomeCard(won: false),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                Expanded(
                  child: _stage == _MemoryStage.completed ||
                          _stage == _MemoryStage.timeUp
                      ? SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildOutcomeCard(
                                won: _stage == _MemoryStage.completed,
                              ),
                              const SizedBox(height: 12),
                              _buildArtifactFactStrip(),
                            ],
                          ),
                        )
                      : _buildFittedCardGrid(),
                ),
                if (_stage == _MemoryStage.playing ||
                    _stage == _MemoryStage.peeking) ...[
                  const SizedBox(height: 10),
                  _buildArtifactFactStrip(),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFittedCardGrid() {
    final cols = _selectedDeck.gridColumns;
    final rows = (_cards.length / cols).ceil().clamp(1, 6);
    const gap = 8.0;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF342D26),
        borderRadius: BorderRadius.circular(8),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availW = constraints.maxWidth;
          final availH = constraints.maxHeight;
          const cardAspect = 0.86;
          final wFromWidth = (availW - gap * (cols - 1)) / cols;
          final wFromHeight =
              ((availH - gap * (rows - 1)) / rows) * cardAspect;
          final cardW = math.min(wFromWidth, wFromHeight).clamp(42.0, 148.0);
          final cardH = cardW / cardAspect;
          final totalGridW = cardW * cols + gap * (cols - 1);
          final totalGridH = cardH * rows + gap * (rows - 1);

          return Center(
            child: SizedBox(
              width: totalGridW,
              height: totalGridH,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: _cards.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: gap,
                  crossAxisSpacing: gap,
                  childAspectRatio: cardAspect,
                ),
                itemBuilder: (context, idx) {
                  final card = _cards[idx];
                  final isMatched = _matchedPairIds.contains(card.item.id);
                  final isRevealed = _stage == _MemoryStage.peeking ||
                      isMatched ||
                      _firstFlippedIndex == idx ||
                      _secondFlippedIndex == idx;

                  return _MemoryTileWidget(
                    card: card,
                    isRevealed: isRevealed,
                    isMatched: isMatched,
                    onTap: () => _handleCardTap(idx),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildArtifactFactStrip() {
    final item = _lastMatchedItem;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF342D26),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFF28221D),
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: Icon(
              item != null
                  ? Icons.auto_stories_outlined
                  : Icons.tips_and_updates_outlined,
              size: 17,
              color: const Color(0xFFD5B87A),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item != null
                      ? '${item.title} · ${item.origin}'
                      : 'Petunjuk Permainan',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Lora',
                    fontFamilyFallback: kLoraFallback,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF3ECE0),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item != null
                      ? item.trivia
                      : 'Temukan setiap pasangan kartu yang sama sebelum timer berakhir. Makin sedikit salah, bintang makin tinggi.',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kInterFallback,
                    fontSize: 11.5,
                    height: 1.4,
                    color: Color(0xFFCBBBA2),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutcomeCard({required bool won}) {
    final stars = won ? _calculateStars() : 0;
    final elapsed = _selectedDeck.durationSeconds - _remainingSeconds;
    final isLoggedIn = _progress.isLoggedIn;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF342D26),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (won)
                Row(
                  children: List.generate(3, (i) {
                    final active = i < stars;
                    return Padding(
                      padding: const EdgeInsets.only(right: 2),
                      child: Icon(
                        active
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 21,
                        color: active
                            ? const Color(0xFFE8C868)
                            : const Color(0xFF6B5F52),
                      ),
                    );
                  }),
                )
              else
                const Icon(
                  Icons.timer_off_outlined,
                  size: 22,
                  color: Color(0xFFE8B8C0),
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  won ? 'Semua Pasangan Cocok!' : 'Waktu Habis!',
                  style: const TextStyle(
                    fontFamily: 'Lora',
                    fontFamilyFallback: kLoraFallback,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF3ECE0),
                  ),
                ),
              ),
              if (won && !_isSaving)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF231E18),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    !isLoggedIn
                        ? 'Login untuk poin'
                        : (_lastEarnedXp > 0
                            ? '+$_lastEarnedXp Poin'
                            : 'Sudah Diklaim'),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kInterFallback,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFD5B87A),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            won
                ? 'Selesai dalam ${_formatClock(elapsed)} · $_moves langkah · $_mistakes kali keliru.'
                : 'Kamu mencocokkan ${_matchedPairIds.length}/${_selectedDeck.pairs.length} pasangan. Coba lagi untuk menuntaskan dek.',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: kInterFallback,
              fontSize: 12.5,
              height: 1.45,
              color: Color(0xFFE5DAC7),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _backToDeckSelect,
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
                    'Pilih Dek Lain',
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
                  label: Text(
                    won ? 'Main Lagi' : 'Coba Lagi',
                    style: const TextStyle(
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
}

class _MemoryTileWidget extends StatelessWidget {
  final _BoardCard card;
  final bool isRevealed;
  final bool isMatched;
  final VoidCallback onTap;

  const _MemoryTileWidget({
    required this.card,
    required this.isRevealed,
    required this.isMatched,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isRevealed ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: isMatched
              ? const Color(0xFF42382D)
              : (isRevealed
                  ? const Color(0xFF28221C)
                  : const Color(0xFF3E352C)),
          borderRadius: BorderRadius.circular(6),
        ),
        clipBehavior: Clip.antiAlias,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: isRevealed
              ? Stack(
                  key: ValueKey('open_${card.slotUid}'),
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      card.item.imageAsset,
                      cacheWidth: 320,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const ColoredBox(
                        color: Color(0xFF28221C),
                        child: Icon(
                          Icons.image_outlined,
                          color: Color(0xFFD5B87A),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 4,
                        ),
                        color: const Color(0xFF1A1612).withValues(alpha: 0.85),
                        child: Text(
                          card.item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kInterFallback,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: isMatched
                                ? const Color(0xFFD5B87A)
                                : const Color(0xFFF3ECE0),
                          ),
                        ),
                      ),
                    ),
                    if (isMatched)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(
                            color: Color(0xFF2A231C),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 12,
                            color: Color(0xFFE8C868),
                          ),
                        ),
                      ),
                  ],
                )
              : Center(
                  key: ValueKey('closed_${card.slotUid}'),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_outlined,
                        size: 20,
                        color: const Color(0xFFCBBBA2).withValues(alpha: 0.58),
                      ),
                      const SizedBox(height: 3),
                      Container(
                        width: 16,
                        height: 2,
                        color: const Color(0xFF5A4B3D),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _SelectionDot extends StatelessWidget {
  final bool selected;

  const _SelectionDot({required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? const Color(0xFFC9AC72) : const Color(0xFF28221D),
      ),
      child: selected
          ? const Icon(
              Icons.check_rounded,
              size: 14,
              color: Color(0xFF231E18),
            )
          : null,
    );
  }
}

class _DeckMetric extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _DeckMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: const Color(0xFFD5B87A)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Lora',
            fontFamilyFallback: kLoraFallback,
            fontSize: 14.5,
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
            fontSize: 10.5,
            color: Color(0xFFB5A895),
          ),
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool alert;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.alert,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: alert ? const Color(0xFF4A2E2E) : const Color(0xFF342D26),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: alert ? const Color(0xFFE8B8C0) : const Color(0xFFD5B87A),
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
