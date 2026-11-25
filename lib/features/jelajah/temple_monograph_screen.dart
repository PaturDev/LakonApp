import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/candi_3d_data.dart';
import '../../models/candi_monograph_data.dart';
import '../../services/learning_progress_service.dart';
import 'temple_3d_view_screen.dart';

const List<String> _kLoraFallback = ['Georgia', 'serif'];
const List<String> _kInterFallback = ['Roboto', 'sans-serif'];

enum MonographType { sejarah, budaya }

class TempleMonographScreen extends StatefulWidget {
  final String initialTempleId;
  final MonographType type;

  const TempleMonographScreen({
    super.key,
    required this.initialTempleId,
    required this.type,
  });

  @override
  State<TempleMonographScreen> createState() => _TempleMonographScreenState();
}

class _TempleMonographScreenState extends State<TempleMonographScreen> {
  static const int _minReadSeconds = 4;
  static const double _scrollCompletionThreshold = 0.80;

  final ScrollController _scrollController = ScrollController();
  final LearningProgressService _progress = LearningProgressService.instance;

  late int _currentIndex;
  Timer? _readTimer;
  int _readSecondsOnCurrent = 0;
  double _currentScrollFraction = 0.0;
  bool _hasMarkedCurrentSession = false;

  @override
  void initState() {
    super.initState();
    final idx = CandiMonograph.list.indexWhere(
      (c) => c.id == widget.initialTempleId,
    );
    _currentIndex = idx >= 0 ? idx : 0;
    _scrollController.addListener(_handleScroll);
    _startReadingTrackerForCurrent();
  }

  @override
  void dispose() {
    _readTimer?.cancel();
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _startReadingTrackerForCurrent() {
    _readTimer?.cancel();
    _readSecondsOnCurrent = 0;
    _currentScrollFraction = 0.0;
    _hasMarkedCurrentSession = false;

    _readTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      _readSecondsOnCurrent++;
      _evaluateReadingCompletion();
    });
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final fraction = maxScroll <= 0
        ? 1.0
        : (_scrollController.offset / maxScroll).clamp(0.0, 1.0);

    if ((fraction - _currentScrollFraction).abs() >= 0.02 || fraction >= 0.99) {
      if (mounted) {
        setState(() => _currentScrollFraction = fraction);
      }
    }

    final temple = CandiMonograph.list[_currentIndex];
    _progress.updateReadingScroll(temple.id, fraction);
    _evaluateReadingCompletion();
  }

  Future<void> _evaluateReadingCompletion() async {
    if (_hasMarkedCurrentSession) return;
    if (_readSecondsOnCurrent < _minReadSeconds) return;

    final maxScroll = _scrollController.hasClients
        ? _scrollController.position.maxScrollExtent
        : 0.0;
    final reachedBottom = maxScroll <= 0 ||
        _currentScrollFraction >= _scrollCompletionThreshold;
    if (!reachedBottom) return;

    _hasMarkedCurrentSession = true;
    final temple = CandiMonograph.list[_currentIndex];
    final section =
        widget.type == MonographType.sejarah ? 'sejarah' : 'budaya';
    final newlyCompleted = await _progress.markTempleRead(
      temple.id,
      section: section,
    );

    if (!mounted) return;
    setState(() {});
    if (newlyCompleted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFFD8BF8A),
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${temple.name} tercatat tuntas di Paspor Candi (+${LearningProgressService.lessonXpReward} poin)',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: _kInterFallback,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFF6F1E8),
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF433A31),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFFB49658), width: 1),
          ),
        ),
      );
    }
  }

  void _selectTemple(int index) {
    if (index < 0 || index >= CandiMonograph.list.length) return;
    setState(() => _currentIndex = index);
    _startReadingTrackerForCurrent();
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _open3DModel(CandiMonograph temple) {
    final item = Candi3DItem.list.firstWhere(
      (e) => e.id == temple.id,
      orElse: () => Candi3DItem.list.first,
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Temple3DViewScreen(temple: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final temple = CandiMonograph.list[_currentIndex];
    final nextIndex = (_currentIndex + 1) % CandiMonograph.list.length;
    final nextTemple = CandiMonograph.list[nextIndex];
    final isSejarah = widget.type == MonographType.sejarah;

    return Scaffold(
      backgroundColor: const Color(0xFF302B27),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // 1. Top Bar Minimalis: Tombol Kembali + Judul Ringkas + Indikator Urutan
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: Color(0xFF494035),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        color: Color(0xFFD8BF8A),
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isSejarah ? 'Sejarah Candi' : 'Budaya Candi',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Lora',
                            fontFamilyFallback: _kLoraFallback,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFF3ECE0),
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          temple.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: _kInterFallback,
                            fontSize: 11.5,
                            color: Color(0xFFC5B89E),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ListenableBuilder(
                    listenable: _progress,
                    builder: (context, _) {
                      final isCompleted = _progress.isTempleCompleted(temple.id);
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF433A31),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isCompleted
                                ? const Color(0xFFD8BF8A).withValues(alpha: 0.7)
                                : const Color(0xFF6B5E4E)
                                    .withValues(alpha: 0.55),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${temple.orderIndex} / ${CandiMonograph.list.length}',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: _kInterFallback,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFE6D4AE),
                              ),
                            ),
                            if (isCompleted) ...[
                              const SizedBox(width: 5),
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 13.5,
                                color: Color(0xFFD8BF8A),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // 1b. Garis tipis progres pembacaan
            ListenableBuilder(
              listenable: _progress,
              builder: (context, _) {
                final done = _progress.isTempleCompleted(temple.id);
                final progressVal = done ? 1.0 : _currentScrollFraction;
                return LinearProgressIndicator(
                  value: progressVal,
                  minHeight: 2.5,
                  backgroundColor: const Color(0xFF494035),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    done ? const Color(0xFFD8BF8A) : const Color(0xFFB49658),
                  ),
                );
              },
            ),

            // 2. Konten Scrollable
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: ListView(
                    controller: _scrollController,
                    physics: const ClampingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      16,
                      6,
                      16,
                      28 + MediaQuery.paddingOf(context).bottom,
                    ),
                    children: [
                  // Hero Card Candi
                  _buildHeroCard(temple),
                  const SizedBox(height: 22),

                  // Judul Besar Fitur: "Sejarah" atau "Budaya"
                  Text(
                    isSejarah ? 'Sejarah' : 'Budaya',
                    style: const TextStyle(
                      fontFamily: 'Lora',
                      fontFamilyFallback: _kLoraFallback,
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFD8BF8A),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Konten Utama sesuai tab Sejarah / Budaya
                  if (isSejarah)
                    ..._buildSejarahBody(temple.sejarah)
                  else
                    ..._buildBudayaBody(temple.budaya),

                  const SizedBox(height: 22),

                  // Tombol Utama: Eksplorasi Model 3D
                  GestureDetector(
                    onTap: () => _open3DModel(temple),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        color: const Color(0xFFB69758),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.view_in_ar_rounded,
                            size: 18,
                            color: Color(0xFF211C18),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              _currentIndex == 0
                                  ? 'Eksplorasi Model 3D ${temple.shortName}'
                                  : 'Eksplorasi Model 3D ${temple.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: _kInterFallback,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF211C18),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Navigasi Monograf Sebelumnya / Selanjutnya
                  if (_currentIndex == 0)
                    GestureDetector(
                      onTap: () => _selectTemple(nextIndex),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF494035),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color:
                                const Color(0xFF6B5E4E).withValues(alpha: 0.6),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 15,
                              color: Color(0xFFD8BF8A),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Lanjut ke Monograf ${nextTemple.name}',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontFamilyFallback: _kInterFallback,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFF2E7D1),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${nextTemple.romanIndex} →',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: _kInterFallback,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                                color: Color(0xFFC5AE81),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    _buildPrevNextCards(
                      prevTemple: CandiMonograph.list[_currentIndex - 1],
                      prevIndex: _currentIndex - 1,
                      nextTemple: nextTemple,
                      nextIndex: nextIndex,
                      isLastTemple:
                          _currentIndex == CandiMonograph.list.length - 1,
                      currentTemple: temple,
                    ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroCard(CandiMonograph temple) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final heroHeight = (screenWidth * 0.56).clamp(216.0, 286.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: heroHeight,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              temple.imageAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  Container(color: const Color(0xFF494035)),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.2),
                    const Color(0xFF211C18).withValues(alpha: 0.55),
                    const Color(0xFF211C18).withValues(alpha: 0.94),
                  ],
                  stops: const [0.0, 0.52, 1.0],
                ),
              ),
            ),
            // Highlight Badge kiri atas
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF241F1A).withValues(alpha: 0.82),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.temple_buddhist_outlined,
                        size: 13,
                        color: Color(0xFFD8BF8A),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          temple.highlightBadge,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: _kInterFallback,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFF2E7D1),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Info Judul & Lokasi Bawah Hero
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4A3D28).withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFFD8BF8A).withValues(alpha: 0.6),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.workspace_premium_outlined,
                          size: 12,
                          color: Color(0xFFD8BF8A),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          temple.heritageBadge,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: _kInterFallback,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                            color: Color(0xFFD8BF8A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    temple.name,
                    style: const TextStyle(
                      fontFamily: 'Lora',
                      fontFamilyFallback: _kLoraFallback,
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFE6D2A6),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    temple.subtitle,
                    style: const TextStyle(
                      fontFamily: 'Lora',
                      fontFamilyFallback: _kLoraFallback,
                      fontSize: 13.5,
                      fontStyle: FontStyle.italic,
                      color: Color(0xFFD8CBB5),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 13,
                        color: Color(0xFFD8BF8A),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          temple.heroLocationLine,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: _kInterFallback,
                            fontSize: 11,
                            color: Color(0xFFC5BCB0),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String trailing) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 3,
              height: 14,
              decoration: BoxDecoration(
                color: const Color(0xFFD8BF8A),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: _kInterFallback,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.9,
                color: Color(0xFFF2E7D1),
              ),
            ),
          ],
        ),
        Text(
          trailing,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: _kInterFallback,
            fontSize: 11,
            color: Color(0xFFB0A699),
          ),
        ),
      ],
    );
  }

  String _monographSubtitle(CandiMonograph c) {
    final roman = c.romanIndex.replaceFirst('CANDI ', '');
    return 'Monografi $roman';
  }

  Widget _buildPrevNextCards({
    required CandiMonograph prevTemple,
    required int prevIndex,
    required CandiMonograph nextTemple,
    required int nextIndex,
    bool isLastTemple = false,
    CandiMonograph? currentTemple,
  }) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => _selectTemple(prevIndex),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF494035),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF6B5E4E).withValues(alpha: 0.45),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '← Sebelumnya',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: _kInterFallback,
                      fontSize: 10.5,
                      color: Color(0xFFC5BCB0),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    prevTemple.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Lora',
                      fontFamilyFallback: _kLoraFallback,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFF6F1E8),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _monographSubtitle(prevTemple),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: _kInterFallback,
                      fontSize: 10.5,
                      color: Color(0xFFC99B93),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: () {
              if (isLastTemple && currentTemple != null) {
                _open3DModel(currentTemple);
              } else {
                _selectTemple(nextIndex);
              }
            },
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF494035),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF6B5E4E).withValues(alpha: 0.45),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Selanjutnya →',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: _kInterFallback,
                      fontSize: 10.5,
                      color: Color(0xFFC5BCB0),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isLastTemple ? 'MODEL 3D' : nextTemple.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontFamily: 'Lora',
                      fontFamilyFallback: _kLoraFallback,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFF6F1E8),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    isLastTemple
                        ? 'Eksplorasi 360°'
                        : _monographSubtitle(nextTemple),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: _kInterFallback,
                      fontSize: 10.5,
                      color: Color(0xFFD8BF8A),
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

  // ===========================================================================
  // KONTEN SEJARAH
  // ===========================================================================
  List<Widget> _buildSejarahBody(SejarahContent data) {
    if (data.customBlocks.isNotEmpty) {
      return data.customBlocks.map(_buildSejarahBlock).toList();
    }

    final widgets = <Widget>[];

    // Optional Headline Title (seperti Candi Cetho)
    if (data.headlineTitle != null) {
      widgets.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 3.5,
              height: 22,
              decoration: BoxDecoration(
                color: const Color(0xFFD8BF8A),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                data.headlineTitle!,
                style: const TextStyle(
                  fontFamily: 'Lora',
                  fontFamilyFallback: _kLoraFallback,
                  fontSize: 19,
                  height: 1.28,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFF6F1E8),
                ),
              ),
            ),
          ],
        ),
      );
      widgets.add(const SizedBox(height: 14));
    }

    // 1. PONDASI DINASTI (atau kartu genealogi/epigrafi)
    if (data.dynastyTitle != null && data.dynastyTitle!.isNotEmpty) {
      widgets.add(
        _buildSectionHeader(data.dynastyTitle!, data.dynastySubtitle ?? ''),
      );
      widgets.add(const SizedBox(height: 12));
    }
    widgets.addAll(data.dynastyCards.map(_buildDynastyCard));

    // 2. KRONIKA PERADABAN / REKAM JEJAK KONSERVASI
    if (data.timelineEvents.isNotEmpty) {
      widgets.add(const SizedBox(height: 16));
      if (data.useCompactTimeline) {
        if (data.chronicleHeaderLabel != null) {
          widgets.add(
            Text(
              data.chronicleHeaderLabel!,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: _kInterFallback,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: Color(0xFFD8BF8A),
              ),
            ),
          );
          widgets.add(const SizedBox(height: 4));
        }
        if (data.chronicleHeaderTitle != null) {
          widgets.add(
            Text(
              data.chronicleHeaderTitle!,
              style: const TextStyle(
                fontFamily: 'Lora',
                fontFamilyFallback: _kLoraFallback,
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: Color(0xFFF6F1E8),
              ),
            ),
          );
          widgets.add(const SizedBox(height: 14));
        }
        for (int idx = 0; idx < data.timelineEvents.length; idx++) {
          widgets.add(
            _buildCompactTimelineItem(
              data.timelineEvents[idx],
              isLast: idx == data.timelineEvents.length - 1,
            ),
          );
        }
      } else {
        widgets.add(
          _buildSectionHeader(
            'KRONIKA PERADABAN',
            data.chronicleRange ?? '',
          ),
        );
        widgets.add(const SizedBox(height: 14));
        for (int idx = 0; idx < data.timelineEvents.length; idx++) {
          widgets.add(
            _buildTimelineItem(
              data.timelineEvents[idx],
              isLast: idx == data.timelineEvents.length - 1,
            ),
          );
        }
      }
    }

    // 3. BUKTI EPIGRAFI KUNO
    if (data.epigraphy != null) {
      widgets.add(const SizedBox(height: 16));
      widgets.add(
        _buildSectionHeader(
          'BUKTI EPIGRAFI KUNO',
          data.epigraphySubtitle ?? 'Prasasti Otentik',
        ),
      );
      widgets.add(const SizedBox(height: 12));
      widgets.add(_buildEpigraphyCard(data.epigraphy!));
    }

    return widgets;
  }

  IconData? _iconFromType(String? iconType) {
    switch (iconType) {
      case 'dash':
        return Icons.remove_rounded;
      case 'bolt':
        return Icons.bolt_rounded;
      case 'air':
        return Icons.air_rounded;
      case 'epigraphy':
        return Icons.history_edu_outlined;
      case 'spiral':
        return Icons.cyclone_rounded;
      case 'temple':
        return Icons.temple_buddhist_outlined;
      case 'book':
        return Icons.menu_book_outlined;
      case 'tree':
        return Icons.park_outlined;
      case 'drop':
        return Icons.water_drop_outlined;
      case 'check':
        return Icons.verified_outlined;
      case 'flask':
        return Icons.science_outlined;
      case 'tools':
        return Icons.handyman_outlined;
      case 'lotus':
        return Icons.spa_outlined;
      case 'paw':
        return Icons.pets_rounded;
      case 'steam':
        return Icons.hot_tub_outlined;
      case 'sparkles':
        return Icons.auto_awesome;
      case 'shield':
        return Icons.shield_outlined;
      case 'smile':
        return Icons.sentiment_satisfied_alt_outlined;
      case 'none':
      case null:
        return null;
      default:
        return Icons.auto_stories_outlined;
    }
  }

  /// Merender penekanan inline dari teks monograf:
  /// `==emas tebal==`, `**putih tebal**`, `~~rose miring~~`, `*miring*`.
  Widget _buildStyledBodyText(String raw, TextStyle baseStyle) {
    final pattern = RegExp(r'==(.+?)==|\*\*(.+?)\*\*|~~(.+?)~~|\*(.+?)\*');
    if (!pattern.hasMatch(raw)) {
      return Text(raw, style: baseStyle);
    }

    final spans = <TextSpan>[];
    int lastEnd = 0;
    for (final match in pattern.allMatches(raw)) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: raw.substring(lastEnd, match.start)));
      }
      if (match.group(1) != null) {
        spans.add(
          TextSpan(
            text: match.group(1),
            style: baseStyle.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFFE5C88B),
            ),
          ),
        );
      } else if (match.group(2) != null) {
        spans.add(
          TextSpan(
            text: match.group(2),
            style: baseStyle.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFFF6F1E8),
            ),
          ),
        );
      } else if (match.group(3) != null) {
        spans.add(
          TextSpan(
            text: match.group(3),
            style: baseStyle.copyWith(
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFE0A3A8),
            ),
          ),
        );
      } else if (match.group(4) != null) {
        spans.add(
          TextSpan(
            text: match.group(4),
            style: baseStyle.copyWith(
              fontStyle: FontStyle.italic,
              color: const Color(0xFFEDE4D4),
            ),
          ),
        );
      }
      lastEnd = match.end;
    }
    if (lastEnd < raw.length) {
      spans.add(TextSpan(text: raw.substring(lastEnd)));
    }

    return Text.rich(TextSpan(style: baseStyle, children: spans));
  }

  Widget _buildSejarahBlock(SejarahBlock block) {
    if (block is SejarahHeaderBlock) {
      return Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (block.eyebrow != null) ...[
              Row(
                children: [
                  if (block.useDot) ...[
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFFD8BF8A),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    block.eyebrow!,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: _kInterFallback,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: Color(0xFFD8BF8A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (block.eyebrow == null && block.useIcon) ...[
                  const Icon(
                    Icons.history_edu_outlined,
                    size: 18,
                    color: Color(0xFFD8BF8A),
                  ),
                  const SizedBox(width: 8),
                ] else if (block.eyebrow == null && block.useDot) ...[
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Color(0xFFD8BF8A),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                ] else if (block.eyebrow == null) ...[
                  Container(
                    width: 3,
                    height: 18,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD8BF8A),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    block.title,
                    style: const TextStyle(
                      fontFamily: 'Lora',
                      fontFamilyFallback: _kLoraFallback,
                      fontSize: 18.5,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFF6F1E8),
                    ),
                  ),
                ),
                if (block.trailing != null) ...[
                  const SizedBox(width: 8),
                  if (block.trailingPillRose)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4.5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF5C363F),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFD99E9E).withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        block.trailing!,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: _kInterFallback,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFEBC0C6),
                        ),
                      ),
                    )
                  else
                    Text(
                      block.trailing!,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: _kInterFallback,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                        color: Color(0xFFC5BCB0),
                      ),
                    ),
                ],
              ],
            ),
          ],
        ),
      );
    }

    if (block is SejarahTopStatsRowBlock) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(block.items.length, (i) {
            final item = block.items[i];
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(
                  right: i < block.items.length - 1 ? 8 : 0,
                ),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF494035),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF6B5E4E).withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.label,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: _kInterFallback,
                        fontSize: 10,
                        color: Color(0xFFC5BCB0),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.value,
                      style: const TextStyle(
                        fontFamily: 'Lora',
                        fontFamilyFallback: _kLoraFallback,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFD8BF8A),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.sublabel,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: _kInterFallback,
                        fontSize: 10,
                        height: 1.35,
                        color: Color(0xFFC5BCB0),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      );
    }

    if (block is SejarahYearListCardBlock) {
      return Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF494035),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFF6B5E4E).withValues(alpha: 0.45),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  block.headerLabel,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: _kInterFallback,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: Color(0xFFD99E9E),
                  ),
                ),
                const Icon(
                  Icons.history_edu_outlined,
                  size: 16,
                  color: Color(0xFFD99E9E),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...block.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 44,
                      child: Text(
                        entry.year,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: _kInterFallback,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFD8BF8A),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.title,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: _kInterFallback,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFF6F1E8),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            entry.body,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: _kInterFallback,
                              fontSize: 12,
                              height: 1.48,
                              color: Color(0xFFD4CCC0),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      );
    }

    if (block is SejarahAzimuthCardBlock) {
      return Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF494035),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFF6B5E4E).withValues(alpha: 0.45),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF28231E),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF5D5244)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        block.azimuthLabel,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: _kInterFallback,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: Color(0xFFF2E7D1),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF5A4D39),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          block.badge,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: _kInterFallback,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFE6D2A6),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildAzimuthNode(
                        icon: Icons.temple_buddhist_outlined,
                        title: 'Mendut',
                        sub: 'Awal Niat',
                        dist: '0.0 km',
                        highlight: false,
                      ),
                      Expanded(
                        child: Container(
                          height: 1.5,
                          margin: const EdgeInsets.only(bottom: 34),
                          color: const Color(0xFFD8BF8A).withValues(alpha: 0.5),
                        ),
                      ),
                      _buildAzimuthNode(
                        icon: Icons.local_fire_department_outlined,
                        title: 'Pawon (Transit)',
                        sub: 'Penyucian Api',
                        dist: 'Jarak 1.150 m',
                        highlight: true,
                      ),
                      Expanded(
                        child: Container(
                          height: 1.5,
                          margin: const EdgeInsets.only(bottom: 34),
                          color: const Color(0xFFD8BF8A).withValues(alpha: 0.5),
                        ),
                      ),
                      _buildAzimuthNode(
                        icon: Icons.account_balance_outlined,
                        title: 'Borobudur',
                        sub: 'Puncak Nirwana',
                        dist: 'Jarak 1.750 m',
                        highlight: false,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              block.title,
              style: const TextStyle(
                fontFamily: 'Lora',
                fontFamilyFallback: _kLoraFallback,
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFFD8BF8A),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              block.body,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: _kInterFallback,
                fontSize: 12.5,
                height: 1.55,
                color: Color(0xFFD4CCC0),
              ),
            ),
          ],
        ),
      );
    }

    if (block is SejarahZoneCardBlock) {
      return Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF494035),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFF6B5E4E).withValues(alpha: 0.45),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.explore_outlined,
                  size: 18,
                  color: Color(0xFFD8BF8A),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    block.title,
                    style: const TextStyle(
                      fontFamily: 'Lora',
                      fontFamilyFallback: _kLoraFallback,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFF6F1E8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              block.subtitle,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: _kInterFallback,
                fontSize: 12,
                height: 1.45,
                color: Color(0xFFC5BCB0),
              ),
            ),
            const SizedBox(height: 12),
            ...block.rows.map((row) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF3E362D),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Color(0xFF5A4E40),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${row.number}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: _kInterFallback,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFD8BF8A),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        row.title,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: _kInterFallback,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFF2E7D1),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      row.rightLabel,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: _kInterFallback,
                        fontSize: 10.5,
                        color: Color(0xFFC5BCB0),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      );
    }

    if (block is SejarahTwoColumnsCardBlock) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildMiniColumnCard(
                  iconType: block.leftIcon,
                  title: block.leftTitle,
                  body: block.leftBody,
                  footer: block.leftFooter,
                  footerRose: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMiniColumnCard(
                  iconType: block.rightIcon,
                  title: block.rightTitle,
                  body: block.rightBody,
                  footer: block.rightFooter,
                  footerRose: false,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (block is SejarahEditorialBlock) {
      return Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (block.eyebrow != null) ...[
              Text(
                block.eyebrow!,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: _kInterFallback,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.7,
                  color: Color(0xFFD8BF8A),
                ),
              ),
              const SizedBox(height: 6),
            ],
            if (block.title != null) ...[
              Text(
                block.title!,
                style: const TextStyle(
                  fontFamily: 'Lora',
                  fontFamilyFallback: _kLoraFallback,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFD8BF8A),
                ),
              ),
              const SizedBox(height: 8),
            ],
            if (block.body != null) ...[
              Text(
                block.body!,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: _kInterFallback,
                  fontSize: 13,
                  height: 1.6,
                  color: Color(0xFFE6DED1),
                ),
              ),
            ],
            if (block.calloutBox != null) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF423A30),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF6B5E4E).withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  block.calloutBox!,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: _kInterFallback,
                    fontSize: 12,
                    height: 1.48,
                    color: Color(0xFFD4CCC0),
                  ),
                ),
              ),
            ],
            if (block.footerCaps != null) ...[
              const SizedBox(height: 16),
              Text(
                block.footerCaps!,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: _kInterFallback,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.7,
                  color: Color(0xFFD8BF8A),
                ),
              ),
            ],
          ],
        ),
      );
    }

    if (block is SejarahTimelineBlock) {
      return Column(
        children: List.generate(block.events.length, (idx) {
          return _buildTimelineItem(
            block.events[idx],
            isLast: idx == block.events.length - 1,
          );
        }),
      );
    }

    if (block is SejarahRichCardBlock) {
      final iconData = _iconFromType(block.iconType);

      if (block.transparentContainer) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (iconData != null) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 2, right: 10),
                  child: Icon(
                    iconData,
                    size: 18,
                    color: const Color(0xFFD8BF8A),
                  ),
                ),
              ],
              Expanded(
                child: Text(
                  block.body ?? '',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: _kInterFallback,
                    fontSize: 12.5,
                    height: 1.55,
                    color: Color(0xFFD4CCC0),
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF494035),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFF6B5E4E).withValues(alpha: 0.45),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (block.imageAsset != null)
              Container(
                width: double.infinity,
                color: const Color(0xFF28231E),
                child: Image.asset(
                  block.imageAsset!,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (_, _, _) => const SizedBox(
                    height: 150,
                    child: Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: Color(0xFF8C7E6A),
                        size: 28,
                      ),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (block.label != null) ...[
                    Row(
                      children: [
                        if (iconData != null && block.title == null) ...[
                          Container(
                            width: 28,
                            height: 28,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: block.badgeRose
                                  ? const Color(0xFF4F383A)
                                  : const Color(0xFF3A332A),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              iconData,
                              size: 15,
                              color: block.badgeRose
                                  ? const Color(0xFFD99E9E)
                                  : const Color(0xFFD8BF8A),
                            ),
                          ),
                        ],
                        Expanded(
                          child: Text(
                            block.label!,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: _kInterFallback,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              color: block.badgeRose
                                  ? const Color(0xFFD99E9E)
                                  : const Color(0xFFD8BF8A),
                            ),
                          ),
                        ),
                        if (block.badge != null && block.rightYear == null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF3A332A),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFF6B5E4E)
                                    .withValues(alpha: 0.45),
                              ),
                            ),
                            child: Text(
                              block.badge!,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: _kInterFallback,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFD4CCC0),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (block.badge != null && block.rightYear != null) ...[
                    Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: block.badgeRose
                                  ? const Color(0xFF634045)
                                  : const Color(0xFF5D503A),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              block.badge!,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: _kInterFallback,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                                color: block.badgeRose
                                    ? const Color(0xFFE7B8BF)
                                    : const Color(0xFFE6D2A6),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          block.rightYear!,
                          style: TextStyle(
                            fontFamily: 'Lora',
                            fontFamilyFallback: _kLoraFallback,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: block.badgeRose
                                ? const Color(0xFFD99E9E)
                                : const Color(0xFFD8BF8A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (block.title != null) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (block.circleBadge != null) ...[
                          Container(
                            width: 34,
                            height: 34,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: block.circleGold
                                  ? const Color(0xFFB69758)
                                  : const Color(0xFF5D503F),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              block.circleBadge!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: _kInterFallback,
                                fontSize: block.circleBadge!.length > 3
                                    ? 8.5
                                    : 10.5,
                                fontWeight: FontWeight.w700,
                                color: block.circleGold
                                    ? const Color(0xFF211C18)
                                    : const Color(0xFFE6D2A6),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ] else if (iconData != null) ...[
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: block.badgeRose
                                  ? const Color(0xFF4F383A)
                                  : const Color(0xFF3A332A),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Icon(
                              iconData,
                              size: 16,
                              color: block.badgeRose
                                  ? const Color(0xFFD99E9E)
                                  : const Color(0xFFD8BF8A),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                block.title!,
                                style: TextStyle(
                                  fontFamily: 'Lora',
                                  fontFamilyFallback: _kLoraFallback,
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w700,
                                  color: block.badgeRose &&
                                          block.rightYear == null
                                      ? const Color(0xFFD99E9E)
                                      : const Color(0xFFF6F1E8),
                                ),
                              ),
                              if (block.subtitle != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  block.subtitle!,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontFamilyFallback: _kInterFallback,
                                    fontSize: 11.5,
                                    color: Color(0xFFD8BF8A),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (block.badge != null &&
                            block.rightYear == null &&
                            block.label == null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF5D503A),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              block.badge!,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: _kInterFallback,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFE6D2A6),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (block.body != null) ...[
                    _buildStyledBodyText(
                      block.body!,
                      const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: _kInterFallback,
                        fontSize: 12.5,
                        height: 1.55,
                        color: Color(0xFFD4CCC0),
                      ),
                    ),
                  ],
                  if (block.quoteText != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF28231E),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (block.quoteLabel != null ||
                              block.quoteBadge != null) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                if (block.quoteLabel != null)
                                  Text(
                                    block.quoteLabel!,
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontFamilyFallback: _kInterFallback,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                      color: Color(0xFFD99E9E),
                                    ),
                                  ),
                                if (block.quoteBadge != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF494035),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      block.quoteBadge!,
                                      style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontFamilyFallback: _kInterFallback,
                                        fontSize: 9.5,
                                        color: Color(0xFFC5BCB0),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                          ],
                          Text(
                            block.quoteText!,
                            style: const TextStyle(
                              fontFamily: 'Lora',
                              fontFamilyFallback: _kLoraFallback,
                              fontSize: 14.5,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w600,
                              height: 1.45,
                              color: Color(0xFFF6F1E8),
                            ),
                          ),
                          if (block.quoteBody != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              block.quoteBody!,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: _kInterFallback,
                                fontSize: 12,
                                height: 1.5,
                                color: Color(0xFFD4CCC0),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  if (block.subItems.isNotEmpty) ...[
                    if (block.title != null ||
                        block.body != null ||
                        block.label != null ||
                        block.quoteText != null)
                      const SizedBox(height: 12),
                    ...List.generate(block.subItems.length, (subIdx) {
                      final sub = block.subItems[subIdx];
                      final isLastSub = subIdx == block.subItems.length - 1;
                      final subIcon = _iconFromType(sub.iconType);
                      final isHighlightSub =
                          sub.accentRose && subIcon != null;
                      return Container(
                        width: double.infinity,
                        margin: EdgeInsets.only(bottom: isLastSub ? 0 : 10),
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: isHighlightSub
                              ? const Color(0xFF584A38)
                              : const Color(0xFF3E362D),
                          borderRadius: BorderRadius.circular(13),
                          border: isHighlightSub
                              ? Border.all(
                                  color: const Color(0xFFD8BF8A)
                                      .withValues(alpha: 0.32),
                                )
                              : null,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (subIcon != null) ...[
                              Container(
                                width: isHighlightSub ? 30 : 20,
                                height: isHighlightSub ? 30 : 20,
                                margin: const EdgeInsets.only(top: 1, right: 10),
                                decoration: isHighlightSub
                                    ? BoxDecoration(
                                        color: const Color(0xFF5C363F),
                                        borderRadius: BorderRadius.circular(9),
                                      )
                                    : null,
                                alignment: Alignment.center,
                                child: Icon(
                                  subIcon,
                                  size: 16,
                                  color: sub.accentRose
                                      ? const Color(0xFFE2A2AA)
                                      : const Color(0xFFD8BF8A),
                                ),
                              ),
                            ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (sub.title != null) ...[
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            sub.title!,
                                            style: TextStyle(
                                              fontFamily: 'Inter',
                                              fontFamilyFallback:
                                                  _kInterFallback,
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: sub.accentRose
                                                  ? const Color(0xFFE0A3A8)
                                                  : (sub.iconType == 'none' ||
                                                          sub.iconType ==
                                                              'lotus'
                                                      ? const Color(0xFFD8BF8A)
                                                      : const Color(
                                                          0xFFF6F1E8)),
                                            ),
                                          ),
                                        ),
                                        if (sub.rightBadge != null) ...[
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 7,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF4F463B),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                sub.rightBadge!,
                                                textAlign: TextAlign.right,
                                                style: const TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontFamilyFallback:
                                                      _kInterFallback,
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xFFE6DED1),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                  ],
                                  _buildStyledBodyText(
                                    sub.body,
                                    const TextStyle(
                                      fontFamily: 'Inter',
                                      fontFamilyFallback: _kInterFallback,
                                      fontSize: 12,
                                      height: 1.48,
                                      color: Color(0xFFD4CCC0),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                  if (block.specBoxes.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(block.specBoxes.length, (i) {
                        final s = block.specBoxes[i];
                        return Expanded(
                          child: Container(
                            margin: EdgeInsets.only(
                              right: i < block.specBoxes.length - 1 ? 10 : 0,
                            ),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF3E362D),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.label,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontFamilyFallback: _kInterFallback,
                                    fontSize: 10.5,
                                    color: Color(0xFFC5BCB0),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  s.value,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontFamilyFallback: _kInterFallback,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: i == 1
                                        ? const Color(0xFFD8BF8A)
                                        : const Color(0xFFF6F1E8),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  s.sublabel,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontFamilyFallback: _kInterFallback,
                                    fontSize: 11,
                                    height: 1.4,
                                    color: Color(0xFFD4CCC0),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                  if (block.statBar.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF383128),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: List.generate(block.statBar.length, (i) {
                          final sb = block.statBar[i];
                          return Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                border: i < block.statBar.length - 1
                                    ? const Border(
                                        right: BorderSide(
                                          color: Color(0xFF5D5244),
                                          width: 0.8,
                                        ),
                                      )
                                    : null,
                              ),
                              child: Column(
                                children: [
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      sb.value,
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontFamily: 'Lora',
                                        fontFamilyFallback: _kLoraFallback,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: i == 1
                                            ? const Color(0xFFD99E9E)
                                            : const Color(0xFFD8BF8A),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    sb.label,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontFamilyFallback: _kInterFallback,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFFC5BCB0),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                  if (block.footerRow.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.only(top: 10),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color:
                                const Color(0xFF6B5E4E).withValues(alpha: 0.4),
                            width: 0.8,
                          ),
                        ),
                      ),
                      child: Row(
                        children: List.generate(block.footerRow.length, (idx) {
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: idx < block.footerRow.length - 1 ? 10 : 0,
                              ),
                              child: Text(
                                block.footerRow[idx],
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontFamilyFallback: _kInterFallback,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFD8BF8A),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                  if (block.afterBody != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      block.afterBody!,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: _kInterFallback,
                        fontSize: 12.5,
                        height: 1.55,
                        color: Color(0xFFD4CCC0),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildAzimuthNode({
    required IconData icon,
    required String title,
    required String sub,
    required String dist,
    required bool highlight,
  }) {
    return Column(
      children: [
        Container(
          width: highlight ? 42 : 34,
          height: highlight ? 42 : 34,
          decoration: BoxDecoration(
            color: highlight
                ? const Color(0xFFC5A35A)
                : const Color(0xFF494035),
            shape: BoxShape.circle,
            border: highlight
                ? Border.all(color: const Color(0xFFF2E7D1), width: 1.5)
                : null,
          ),
          child: Icon(
            icon,
            size: highlight ? 20 : 16,
            color: highlight
                ? const Color(0xFF211C18)
                : const Color(0xFFE6D2A6),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: _kInterFallback,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: highlight
                ? const Color(0xFFD8BF8A)
                : const Color(0xFFF2E7D1),
          ),
        ),
        Text(
          sub,
          style: TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: _kInterFallback,
            fontSize: 9,
            color: highlight
                ? const Color(0xFFD99E9E)
                : const Color(0xFFB5ABA0),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          dist,
          style: TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: _kInterFallback,
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            color: highlight
                ? const Color(0xFFD8BF8A)
                : const Color(0xFFC5BCB0),
          ),
        ),
      ],
    );
  }

  Widget _buildDynastyCard(DynastyInfoCard card) {
    IconData iconData = Icons.translate_rounded;
    if (card.iconType == 'founder') iconData = Icons.account_balance_outlined;
    if (card.iconType == 'architect') iconData = Icons.architecture_rounded;
    if (card.iconType == 'epigraphy') iconData = Icons.history_edu_outlined;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF494035),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF6B5E4E).withValues(alpha: 0.45),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: const Color(0xFF3A332A),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  iconData,
                  size: 16,
                  color: const Color(0xFFD8BF8A),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  card.label,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: _kInterFallback,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: Color(0xFFCBB282),
                  ),
                ),
              ),
              if (card.badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3.5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3A332A),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFFB69758).withValues(alpha: 0.5),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    card.badge!,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: _kInterFallback,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFD8BF8A),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            card.title,
            style: TextStyle(
              fontFamily: 'Lora',
              fontFamilyFallback: _kLoraFallback,
              fontSize: 17.5,
              fontStyle: card.italicTitle ? FontStyle.italic : FontStyle.normal,
              fontWeight: FontWeight.w700,
              color: const Color(0xFFF6F1E8),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            card.body,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: _kInterFallback,
              fontSize: 12.5,
              height: 1.55,
              color: Color(0xFFD4CCC0),
            ),
          ),
          if (card.embeddedQuoteText != null) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF5A4E40),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (card.embeddedQuoteLabel != null) ...[
                    Row(
                      children: [
                        const Icon(
                          Icons.menu_book_outlined,
                          size: 13,
                          color: Color(0xFFD99E9E),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            card.embeddedQuoteLabel!,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: _kInterFallback,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                              color: Color(0xFFD99E9E),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                  Text(
                    card.embeddedQuoteText!,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: _kInterFallback,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      height: 1.52,
                      color: Color(0xFFE6DED1),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (card.specBoxes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: List.generate(card.specBoxes.length, (i) {
                final s = card.specBoxes[i];
                return Expanded(
                  child: Container(
                    margin: EdgeInsets.only(
                      right: i < card.specBoxes.length - 1 ? 10 : 0,
                    ),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3E362D),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.label,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: _kInterFallback,
                            fontSize: 10.5,
                            color: Color(0xFFC5BCB0),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.value,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: _kInterFallback,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFF6F1E8),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          s.sublabel,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: _kInterFallback,
                            fontSize: 10.5,
                            color: s.accentRose
                                ? const Color(0xFFD99E9E)
                                : const Color(0xFFD8BF8A),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
          if (card.diagramImageAsset != null) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                card.diagramImageAsset!,
                width: double.infinity,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
                errorBuilder: (_, _, _) => _buildDovetailJointIllustration(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCompactTimelineItem(ChronicleEvent ev, {required bool isLast}) {
    final accentColor = ev.isAlert
        ? const Color(0xFFD99E9E)
        : const Color(0xFFD8BF8A);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                const SizedBox(height: 3),
                Container(
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                    color: accentColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF302B27),
                      width: 2,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      color: const Color(0xFF6B5E4E).withValues(alpha: 0.6),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: ev.year,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: _kInterFallback,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: accentColor,
                          ),
                        ),
                        TextSpan(
                          text: '  • ${ev.tag}',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: _kInterFallback,
                            fontSize: 11.5,
                            color: Color(0xFFC5BCB0),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ev.description,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: _kInterFallback,
                      fontSize: 12,
                      height: 1.5,
                      color: Color(0xFFD4CCC0),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Diagram vektor lokal Interlocking Dovetail Joint (tanpa perlu download gambar)
  Widget _buildDovetailJointIllustration() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF28231E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF5D5244),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 92,
            width: double.infinity,
            child: CustomPaint(
              painter: _DovetailDiagramPainter(),
            ),
          ),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'INTERLOCKING DOVETAIL JOINT',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: _kInterFallback,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: Color(0xFFD8BF8A),
                ),
              ),
              Text(
                'TANPA MORTAR PEREKAT',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: _kInterFallback,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFAFA598),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(ChronicleEvent ev, {required bool isLast}) {
    final dotColor = ev.isAlert
        ? const Color(0xFFD99E9E)
        : (ev.isHighlight ? const Color(0xFFE6C573) : const Color(0xFFCBB282));
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                const SizedBox(height: 6),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: const Color(0xFF302B27),
                    shape: BoxShape.circle,
                    border: Border.all(color: dotColor, width: 2.2),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      color: const Color(0xFF6B5E4E).withValues(alpha: 0.6),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF494035),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF6B5E4E).withValues(alpha: 0.45),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        ev.year,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: _kInterFallback,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: ev.isAlert
                              ? const Color(0xFFD99E9E)
                              : const Color(0xFFD8BF8A),
                        ),
                      ),
                      if (ev.tag.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: ev.isHighlight
                                ? const Color(0xFF69483B)
                                : const Color(0xFF3A332A),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            ev.tag,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: _kInterFallback,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: ev.isHighlight
                                  ? const Color(0xFFF6E3CE)
                                  : const Color(0xFFC5BCB0),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    ev.title,
                    style: const TextStyle(
                      fontFamily: 'Lora',
                      fontFamilyFallback: _kLoraFallback,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFF6F1E8),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ev.description,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: _kInterFallback,
                      fontSize: 12,
                      height: 1.5,
                      color: Color(0xFFD4CCC0),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEpigraphyCard(EpigraphyProof proof) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF494035),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF6B5E4E).withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.history_edu_outlined,
                size: 18,
                color: Color(0xFFD8BF8A),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  proof.title,
                  style: const TextStyle(
                    fontFamily: 'Lora',
                    fontFamilyFallback: _kLoraFallback,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF6F1E8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF3A332A),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  proof.yearBadge,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: _kInterFallback,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFD8BF8A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF383128),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFF5D5244),
                width: 0.9,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  proof.quoteLabel,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: _kInterFallback,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: Color(0xFFCBB282),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  proof.quoteText,
                  style: const TextStyle(
                    fontFamily: 'Lora',
                    fontFamilyFallback: _kLoraFallback,
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    height: 1.45,
                    color: Color(0xFFF6F1E8),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  proof.translationText,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: _kInterFallback,
                    fontSize: 12,
                    height: 1.5,
                    color: Color(0xFFD4CCC0),
                  ),
                ),
              ],
            ),
          ),
          if (proof.extraNoteTitle != null && proof.extraNoteBody != null) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.auto_stories_outlined,
                    size: 14,
                    color: Color(0xFFD8BF8A),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        proof.extraNoteTitle!,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: _kInterFallback,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFF2E7D1),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        proof.extraNoteBody!,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: _kInterFallback,
                          fontSize: 11.5,
                          height: 1.45,
                          color: Color(0xFFC5BCB0),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMiniColumnCard({
    required String iconType,
    required String title,
    required String body,
    required String footer,
    required bool footerRose,
  }) {
    final icon = _iconFromType(iconType) ?? Icons.auto_awesome;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF494035),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF6B5E4E).withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: const Color(0xFF3A332A),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: const Color(0xFFD8BF8A)),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Lora',
              fontFamilyFallback: _kLoraFallback,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFFF6F1E8),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: _kInterFallback,
              fontSize: 11.5,
              height: 1.48,
              color: Color(0xFFD4CCC0),
            ),
          ),
          const Spacer(),
          const SizedBox(height: 10),
          Text(
            footer,
            style: TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: _kInterFallback,
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: footerRose
                  ? const Color(0xFFD99E9E)
                  : const Color(0xFFD8BF8A),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // KONTEN BUDAYA
  // ===========================================================================
  List<Widget> _buildBudayaBody(BudayaContent data) {
    if (data.customBlocks.isNotEmpty) {
      return data.customBlocks.map(_buildSejarahBlock).toList();
    }
    return [
      _buildSectionHeader(data.sectionTitle, data.sectionSubtitle),
      const SizedBox(height: 14),
      ...data.layers.map(_buildCosmologyCard),
    ];
  }

  Widget _buildCosmologyCard(CosmologyLayerCard layer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF494035),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF7D6E59).withValues(alpha: 0.55),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: layer.levelNumber == 1
                            ? const Color(0xFF5C363F)
                            : (layer.levelNumber == 2
                                ? const Color(0xFF6A5344)
                                : const Color(0xFF6B593B)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        layer.badge,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: _kInterFallback,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: layer.levelNumber == 1
                              ? const Color(0xFFEBC0C6)
                              : const Color(0xFFF2E7D1),
                        ),
                      ),
                    ),
                    Text(
                      layer.terraceLabel,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: _kInterFallback,
                        fontSize: 11,
                        color: Color(0xFFC5BCB0),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: layer.levelNumber == 3
                      ? const Color(0xFFEDE2CE)
                      : const Color(0xFF5D5244),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${layer.levelNumber}',
                  style: TextStyle(
                    fontFamily: 'Lora',
                    fontFamilyFallback: _kLoraFallback,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: layer.levelNumber == 3
                        ? const Color(0xFF2B241B)
                        : const Color(0xFFF2E7D1),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            layer.title,
            style: const TextStyle(
              fontFamily: 'Lora',
              fontFamilyFallback: _kLoraFallback,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFFF6F1E8),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            layer.subtitle,
            style: const TextStyle(
              fontFamily: 'Lora',
              fontFamilyFallback: _kLoraFallback,
              fontSize: 12.5,
              fontStyle: FontStyle.italic,
              color: Color(0xFFD8BF8A),
            ),
          ),
          const SizedBox(height: 10),
          _buildStyledBodyText(
            layer.description,
            const TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: _kInterFallback,
              fontSize: 12.5,
              height: 1.55,
              color: Color(0xFFDAD2C5),
            ),
          ),

          // Stat Boxes 2 kolom (seperti 72 Stupa | 0 Relief)
          if (layer.statBoxes.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              children: List.generate(layer.statBoxes.length, (i) {
                final s = layer.statBoxes[i];
                return Expanded(
                  child: Container(
                    margin: EdgeInsets.only(
                      right: i < layer.statBoxes.length - 1 ? 10 : 0,
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3A332A),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text(
                          s.value,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: _kInterFallback,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFE6D2A6),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          s.label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: _kInterFallback,
                            fontSize: 10.5,
                            color: Color(0xFFB5ABA0),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],

          // Chips Statistik (seperti 1.300 Panel Naratif | 1.212 Panel Dekoratif | 432 Relung Arca)
          if (layer.chips.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: layer.chips.map((chip) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3A332A),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    chip,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: _kInterFallback,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFE6D2A6),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],

          // Footer Notes (seperti 160 Panel Terkubur · 4 Panel Terbuka di Sudut Tenggara)
          if (layer.footerNotes.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF3A332A),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: List.generate(layer.footerNotes.length, (i) {
                  final note = layer.footerNotes[i];
                  final isRose = i > 0 && layer.levelNumber == 1;
                  return Expanded(
                    child: Text(
                      note,
                      textAlign: i == 0 ? TextAlign.left : TextAlign.right,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: _kInterFallback,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isRose
                            ? const Color(0xFFE0A3A8)
                            : const Color(0xFFD8BF8A),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Ilustrasi skematik batu pengunci Interlocking Dovetail Joint
class _DovetailDiagramPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = const Color(0xFFCBB282).withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final fillLower = Paint()
      ..color = const Color(0xFF433B32)
      ..style = PaintingStyle.fill;

    final fillUpper = Paint()
      ..color = const Color(0xFF554B3F)
      ..style = PaintingStyle.fill;

    final cx = size.width / 2;
    final cy = size.height / 2;

    // Blok batu bawah dengan takikan ekor burung
    final lower = Path()
      ..moveTo(cx - 72, cy + 4)
      ..lineTo(cx - 18, cy + 4)
      ..lineTo(cx - 12, cy + 16)
      ..lineTo(cx + 12, cy + 16)
      ..lineTo(cx + 18, cy + 4)
      ..lineTo(cx + 72, cy + 4)
      ..lineTo(cx + 72, cy + 34)
      ..lineTo(cx - 72, cy + 34)
      ..close();

    // Blok batu atas yang mengunci ke bawah
    final upper = Path()
      ..moveTo(cx - 56, cy - 34)
      ..lineTo(cx + 56, cy - 34)
      ..lineTo(cx + 56, cy - 10)
      ..lineTo(cx + 16, cy - 10)
      ..lineTo(cx + 11, cy + 1)
      ..lineTo(cx - 11, cy + 1)
      ..lineTo(cx - 16, cy - 10)
      ..lineTo(cx - 56, cy - 10)
      ..close();

    canvas.drawPath(lower, fillLower);
    canvas.drawPath(lower, strokePaint);
    canvas.drawPath(upper, fillUpper);
    canvas.drawPath(upper, strokePaint);

    // Garis panah pengunci di tengah
    final guidePaint = Paint()
      ..color = const Color(0xFFE6C573)
      ..strokeWidth = 1.4;
    canvas.drawLine(Offset(cx, cy + 2), Offset(cx, cy + 13), guidePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
