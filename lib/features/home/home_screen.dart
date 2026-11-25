import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../models/candi_monograph_data.dart';
import '../../services/learning_progress_service.dart';
import '../ai/ai_screen.dart';
import '../jelajah/jelajah_screen.dart';
import '../jelajah/temple_monograph_screen.dart';
import '../kuis/kuis_screen.dart';
import '../kuis/widgets/kuis_shared_widgets.dart'
    show showLeaveQuizConfirmationDialog;
import '../profile/profile_screen.dart';

const List<String> kLoraFallback = ['Georgia', 'serif'];
const List<String> kInterFallback = ['Roboto', 'sans-serif'];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  static const int _kLoopMultiplier = 400;

  static const List<String> _homeHeroImages = [
    'assets/images/home/borobudurbg.jpeg',
    'assets/images/home/prambananbg.jpeg',
    'assets/images/home/mendutbg.jpeg',
    'assets/images/home/gedongbg.jpeg',
    'assets/images/home/plaosanbg.jpeg',
    'assets/images/home/sewubg.jpeg',
    'assets/images/home/cethobg.jpeg',
    'assets/images/home/sukuhbg.jpeg',
    'assets/images/home/pawonbg.jpeg',
  ];

  static const String _templeMapAsset = 'assets/images/peta_candi_jateng.jpg';

  int _selectedIndex = 0;
  int _heroImageIndex = 0;
  int _carouselIndex = 0;
  int _slideDirection = 1;
  bool _isUserDragging = false;
  bool _didPrecacheHero = false;
  bool _isQuizInQuestionMode = true;
  bool _hasActiveQuizProgress = false;
  bool _isQuizLeaveDialogOpen = false;

  bool get _isAiBlocked => _selectedIndex == 2 && _isQuizInQuestionMode;

  static const List<String> _tabDestinationLabels = [
    'Beranda',
    'Jelajah 3D',
    'Kuis',
    'Profil Akun',
  ];

  late final PageController _carouselController;
  late final AnimationController _heroBreathController;
  Timer? _heroFadeTimer;
  Timer? _autoSlideTimer;
  Timer? _resumeAutoTimer;

  final LearningProgressService _progress = LearningProgressService.instance;

  int get _initialVirtualPage =>
      CandiMonograph.list.length * _kLoopMultiplier;

  @override
  void initState() {
    super.initState();
    _carouselController = PageController(
      initialPage: _initialVirtualPage,
    );

    _heroBreathController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat(reverse: true);

    _startHeroFadeSlideshow();
    _startAutoSlide();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didPrecacheHero) {
      _didPrecacheHero = true;
      for (final assetPath in _homeHeroImages) {
        precacheImage(AssetImage(assetPath), context);
      }
      precacheImage(const AssetImage(_templeMapAsset), context);
    }
  }

  @override
  void dispose() {
    _heroFadeTimer?.cancel();
    _autoSlideTimer?.cancel();
    _resumeAutoTimer?.cancel();
    _heroBreathController.dispose();
    _carouselController.dispose();
    super.dispose();
  }

  void _startHeroFadeSlideshow() {
    _heroFadeTimer?.cancel();
    _heroFadeTimer = Timer.periodic(const Duration(milliseconds: 4400), (_) {
      if (!mounted || _selectedIndex != 0) return;
      setState(() {
        _heroImageIndex = (_heroImageIndex + 1) % _homeHeroImages.length;
      });
    });
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = Timer.periodic(const Duration(milliseconds: 6200), (_) {
      if (!mounted || _selectedIndex != 0 || _isUserDragging) return;
      if (!_carouselController.hasClients) return;
      final currentPage =
          (_carouselController.page ?? _initialVirtualPage.toDouble()).round();
      _carouselController.animateToPage(
        currentPage + 1,
        duration: const Duration(milliseconds: 760),
        curve: Curves.easeInOutQuart,
      );
    });
  }

  void _pauseAutoSlideTemporarily() {
    _isUserDragging = true;
    _resumeAutoTimer?.cancel();
    _resumeAutoTimer = Timer(const Duration(seconds: 7), () {
      if (mounted) {
        _isUserDragging = false;
      }
    });
  }

  void _stepCarousel(int delta) {
    HapticFeedback.selectionClick();
    _pauseAutoSlideTemporarily();
    if (_carouselController.hasClients) {
      final currentPage =
          (_carouselController.page ?? _initialVirtualPage.toDouble()).round();
      _carouselController.animateToPage(
        currentPage + delta,
        duration: const Duration(milliseconds: 560),
        curve: Curves.easeOutCubic,
      );
    } else {
      final total = CandiMonograph.list.length;
      setState(() {
        _slideDirection = delta >= 0 ? 1 : -1;
        _carouselIndex = (_carouselIndex + delta) % total;
        if (_carouselIndex < 0) _carouselIndex += total;
      });
    }
  }

  void _jumpToTempleIndex(int targetIndex) {
    if (targetIndex == _carouselIndex) return;
    HapticFeedback.selectionClick();
    _pauseAutoSlideTemporarily();
    if (!_carouselController.hasClients) {
      setState(() => _carouselIndex = targetIndex);
      return;
    }
    final total = CandiMonograph.list.length;
    final currentPage =
        (_carouselController.page ?? _initialVirtualPage.toDouble()).round();
    final currentMod = ((currentPage % total) + total) % total;
    int diff = targetIndex - currentMod;
    if (diff > total ~/ 2) diff -= total;
    if (diff < -(total ~/ 2)) diff += total;

    _carouselController.animateToPage(
      currentPage + diff,
      duration: const Duration(milliseconds: 560),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _selectTab(int index) async {
    final nextIndex = index.clamp(0, _navIcons.length - 1);
    if (nextIndex == _selectedIndex) return;

    if (_selectedIndex == 2 && _hasActiveQuizProgress && nextIndex != 2) {
      if (_isQuizLeaveDialogOpen) return;
      HapticFeedback.mediumImpact();
      setState(() => _isQuizLeaveDialogOpen = true);
      final shouldLeave = await showLeaveQuizConfirmationDialog(
        context,
        destinationLabel: _tabDestinationLabels[nextIndex],
      );
      if (!mounted) return;
      setState(() => _isQuizLeaveDialogOpen = false);
      if (!shouldLeave) return;
    }

    HapticFeedback.selectionClick();
    setState(() {
      _selectedIndex = nextIndex;
      _hasActiveQuizProgress = false;
      if (nextIndex == 2) {
        _isQuizInQuestionMode = true;
      }
    });
  }

  void _openMonograph(String templeId, MonographType type) {
    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 360),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (context, animation, secondaryAnimation) =>
            TempleMonographScreen(
          initialTempleId: templeId,
          type: type,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.0, 0.045),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  void _openAiScreen() {
    if (_isAiBlocked) {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFF3E352B),
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: const Color(0xFFD6BE8E).withValues(alpha: 0.35),
              ),
            ),
            duration: const Duration(seconds: 2),
            content: const Row(
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 18,
                  color: Color(0xFFE0C083),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Asisten AI diblokir saat sedang mengerjakan soal kuis.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kInterFallback,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFFF3ECE0),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      return;
    }

    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 360),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const AIScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final slideAnimation = Tween<Offset>(
            begin: const Offset(0.0, 1.0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            ),
          );

          final fadeAnimation = Tween<double>(
            begin: 0.85,
            end: 1.0,
          ).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOut,
            ),
          );

          return SlideTransition(
            position: slideAnimation,
            child: FadeTransition(
              opacity: fadeAnimation,
              child: child,
            ),
          );
        },
      ),
    );
  }

  static const _navIcons = [
    Icons.home_outlined,
    Icons.explore_outlined,
    Icons.emoji_events_outlined,
    Icons.person_outline_rounded,
  ];

  // ===========================================================================
  // HOME PAGE (RESPONSIVE + ARROWS BESIDE IMAGE + FLUID TRANSITIONS)
  // ===========================================================================
  Widget _buildHomePage() {
    final temples = CandiMonograph.list;
    final activeTemple = temples[_carouselIndex];

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: const Color(0xFF2B2621),
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final isCompact = width < 375;
            final isLarge = width >= 400 || height >= 760;
            final horizontalPad = isCompact ? 14.0 : (isLarge ? 20.0 : 18.0);
            final contentWidth =
                (width - horizontalPad * 2).clamp(260.0, 560.0);
            final heroHeight =
                (height * 0.25).clamp(isCompact ? 184.0 : 198.0, 242.0);
            final showcaseImageHeight =
                (contentWidth * 0.58).clamp(isCompact ? 202.0 : 216.0, 276.0);

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView(
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    horizontalPad,
                    10,
                    horizontalPad,
                    24,
                  ),
                  children: [
                    // 1. Top Header Bar
                    _buildTopHeader(),
                    const SizedBox(height: 14),

                    // 2. Living Hero Banner
                    _buildHeroBanner(
                      isCompact: isCompact,
                      height: heroHeight,
                    ),
                    const SizedBox(height: 14),

                    // 3. Peta Persebaran 9 Candi Jawa Tengah
                    _buildTempleMapCard(isCompact: isCompact),
                    const SizedBox(height: 14),

                    // 4. Unified Candi Showcase Card (Arrows Left & Right of Image + Fluid Transitions)
                    _buildShowcaseCard(
                      temples: temples,
                      activeTemple: activeTemple,
                      isCompact: isCompact,
                      isLarge: isLarge,
                      imageHeight: showcaseImageHeight,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopHeader() {
    return ListenableBuilder(
      listenable: _progress,
      builder: (context, _) {
        return Row(
          children: [
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  Text(
                    'Beranda',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Lora',
                      fontFamilyFallback: kLoraFallback,
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                      height: 1.15,
                      color: Color(0xFFF3ECE0),
                    ),
                  ),
                  ],
              ),
            ),
            const SizedBox(width: 8),
            _PressableScale(
              onTap: () => _selectTab(3),
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 5, 6, 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF383129),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: const Color(0xFFD6BE8E).withValues(alpha: 0.28),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${_progress.completedCount}/${LearningProgressService.totalTargets}',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFE5D5B5),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: Color(0xFFD5B87A),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _progress.initials,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: kInterFallback,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF26201A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeroBanner({
    required bool isCompact,
    required double height,
  }) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF1B1612),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFD6BE8E).withValues(alpha: 0.28),
          width: 1.0,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: ColoredBox(
          color: const Color(0xFF1B1612),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Subtle slow Ken-Burns motion + Fade-In / Fade-Out Candi Home Images
              AnimatedBuilder(
                animation: _heroBreathController,
                builder: (context, child) {
                  final t = Curves.easeInOutSine.transform(
                    _heroBreathController.value,
                  );
                  final scale = 1.08 + (t * 0.05);
                  final dx = (t - 0.5) * 6.0;
                  return Transform.translate(
                    offset: Offset(dx, 0),
                    child: Transform.scale(
                      scale: scale,
                      child: child,
                    ),
                  );
                },
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 1200),
                  reverseDuration: const Duration(milliseconds: 1200),
                  switchInCurve: Curves.easeInOutCubic,
                  switchOutCurve: Curves.easeInOutCubic,
                  layoutBuilder: (currentChild, previousChildren) {
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        ...previousChildren,
                        ?currentChild,
                      ],
                    );
                  },
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: child,
                    );
                  },
                  child: Image.asset(
                    _homeHeroImages[_heroImageIndex],
                    key: ValueKey<String>(_homeHeroImages[_heroImageIndex]),
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) =>
                        Container(color: const Color(0xFF1B1612)),
                  ),
                ),
              ),

              // Warm dusk vertical gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF1E1915).withValues(alpha: 0.34),
                      const Color(0xFF1E1915).withValues(alpha: 0.52),
                      const Color(0xFF1B1612).withValues(alpha: 0.94),
                    ],
                    stops: const [0.0, 0.50, 1.0],
                  ),
                ),
              ),

              // Subtle corner vignette so bright sky edges never look stark white
              Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 1.05,
                    colors: [
                      Colors.transparent,
                      const Color(0xFF1B1612).withValues(alpha: 0.52),
                    ],
                    stops: const [0.55, 1.0],
                  ),
                ),
              ),

          // Top badges (Flexible so they NEVER overflow on narrow viewports)
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Row(
              children: [
                const Spacer(),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF26201B).withValues(alpha: 0.74),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 12,
                        color: Color(0xFFD5B87A),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Jawa Tengah',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: kInterFallback,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFFEADBC0),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Welcome Headline
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'WELCOME TO THE',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Lora',
                    fontFamilyFallback: kLoraFallback,
                    fontSize: isCompact ? 18 : 20,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                    color: const Color(0xFFF5EFE6),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'LakonApp',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Lora',
                    fontFamilyFallback: kLoraFallback,
                    fontSize: isCompact ? 24 : 27,
                    fontWeight: FontWeight.w700,
                    height: 1.08,
                    color: const Color(0xFFE0C083),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
        ),
      ),
    );
  }

  /// Kartu Peta Persebaran 9 Candi Jawa Tengah (tepat di atas Warisan Nusantara)
  Widget _buildTempleMapCard({required bool isCompact}) {
    return _PressableScale(
      onTap: _openFullMapViewer,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(
          isCompact ? 10 : 12,
          12,
          isCompact ? 10 : 12,
          12,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF342D26),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: const Color(0xFFD6BE8E).withValues(alpha: 0.24),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.20),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.map_outlined,
                    size: 13.5,
                    color: Color(0xFFD5B87A),
                  ),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'PETA 9 CANDI',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.25,
                        color: Color(0xFFBBA782),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3.5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF26201A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFD6BE8E).withValues(alpha: 0.26),
                        width: 0.9,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.zoom_out_map_rounded,
                          size: 11.5,
                          color: Color(0xFFE0C083),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Perbesar',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kInterFallback,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFEADBC0),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF1B1612),
                borderRadius: BorderRadius.circular(16),
              ),
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFD6BE8E).withValues(alpha: 0.25),
                  width: 1.0,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 16 / 9.5,
                  child: Image.asset(
                    _templeMapAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: const Color(0xFF1B1612),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.map_outlined,
                        color: Color(0xFF8C7E6A),
                        size: 32,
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
  }

  void _openFullMapViewer() {
    HapticFeedback.selectionClick();
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.88),
      builder: (dialogContext) {
        return Dialog.fullscreen(
          backgroundColor: const Color(0xFF181410),
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 12, 10),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Peta Candi',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Lora',
                                fontFamilyFallback: kLoraFallback,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFF3ECE0),
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Cubit layar untuk memperbesar lokasi candi',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: kInterFallback,
                                fontSize: 11.5,
                                color: Color(0xFFB5A895),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        tooltip: 'Tutup peta',
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFFE5CFA4),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: InteractiveViewer(
                    minScale: 1.0,
                    maxScale: 4.5,
                    child: Center(
                      child: Image.asset(
                        _templeMapAsset,
                        fit: BoxFit.contain,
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

  /// Showcase Card with Left & Right Arrows flanking the animated Candi image.
  Widget _buildShowcaseCard({
    required List<CandiMonograph> temples,
    required CandiMonograph activeTemple,
    required bool isCompact,
    required bool isLarge,
    required double imageHeight,
  }) {
    final total = temples.length;
    final formattedIdx = (_carouselIndex + 1).toString().padLeft(2, '0');
    final formattedTotal = total.toString().padLeft(2, '0');
    final arrowSize = isCompact ? 34.0 : (isLarge ? 40.0 : 38.0);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        isCompact ? 12 : 16,
        16,
        isCompact ? 12 : 16,
        18,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF342D26),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFD6BE8E).withValues(alpha: 0.24),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.20),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Subtle top counter bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'WARISAN NUSANTARA',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kInterFallback,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.3,
                      color: Color(0xFFBBA782),
                    ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  child: Text(
                    '$formattedIdx / $formattedTotal',
                    key: ValueKey(_carouselIndex),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kInterFallback,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                      color: Color(0xFF9E9281),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Row: [ < Arrow ]  [ Animated Parallax Candi Image ]  [ > Arrow ]
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _PressableScale(
                onTap: () => _stepCarousel(-1),
                child: Container(
                  width: arrowSize,
                  height: arrowSize,
                  decoration: BoxDecoration(
                    color: const Color(0xFF26201A),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFD6BE8E).withValues(alpha: 0.32),
                      width: 1,
                    ),
                  ),
                  child: const Icon(
                    Icons.chevron_left_rounded,
                    color: Color(0xFFE5CFA4),
                    size: 21,
                  ),
                ),
              ),
              SizedBox(width: isCompact ? 8 : 11),

              // Center Animated Image Viewport
              Expanded(
                child: SizedBox(
                  height: imageHeight,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B1612),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.28),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    foregroundDecoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFE2CCA0).withValues(alpha: 0.28),
                        width: 1.0,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (notification is UserScrollNotification &&
                            notification.direction != ScrollDirection.idle) {
                          _pauseAutoSlideTemporarily();
                        }
                        return false;
                      },
                      child: PageView.builder(
                        controller: _carouselController,
                        physics: const BouncingScrollPhysics(),
                        onPageChanged: (virtualPage) {
                          final nextIdx = ((virtualPage % total) + total) % total;
                          if (nextIdx != _carouselIndex) {
                            int diff = nextIdx - _carouselIndex;
                            if (diff > total ~/ 2) diff -= total;
                            if (diff < -(total ~/ 2)) diff += total;
                            setState(() {
                              _slideDirection = diff >= 0 ? 1 : -1;
                              _carouselIndex = nextIdx;
                            });
                          }
                        },
                        itemBuilder: (context, virtualIndex) {
                          final idx = ((virtualIndex % total) + total) % total;
                          final temple = temples[idx];

                          return AnimatedBuilder(
                            animation: _carouselController,
                            builder: (context, _) {
                              double page = _initialVirtualPage.toDouble();
                              if (_carouselController.hasClients &&
                                  _carouselController.position.haveDimensions) {
                                page = _carouselController.page ?? page;
                              }
                              final delta =
                                  (virtualIndex - page).clamp(-1.0, 1.0);
                              final absDelta = delta.abs();
                              final eased =
                                  Curves.easeOutCubic.transform(1.0 - absDelta);

                              // Modern camera-window parallax + subtle depth zoom
                              final imageScale = 1.15 + (0.06 * absDelta);
                              final parallaxAlign = Alignment(delta * 0.65, 0);
                              final contentOpacity =
                                  (1.0 - (absDelta * 1.15)).clamp(0.0, 1.0);

                              return GestureDetector(
                                onTap: () => _openMonograph(
                                  temple.id,
                                  MonographType.sejarah,
                                ),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Transform.scale(
                                      scale: imageScale,
                                      child: Image.asset(
                                        temple.imageAsset,
                                        fit: BoxFit.cover,
                                        alignment: parallaxAlign,
                                        errorBuilder: (_, _, _) => Container(
                                          color: const Color(0xFF3E352C),
                                        ),
                                      ),
                                    ),

                                    // Editorial bottom gradient
                                    Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            const Color(0xFF1A1511)
                                                .withValues(alpha: 0.14),
                                            Colors.transparent,
                                            const Color(0xFF181410)
                                                .withValues(alpha: 0.88),
                                          ],
                                          stops: const [0.0, 0.42, 1.0],
                                        ),
                                      ),
                                    ),

                                    // Bottom Village + Year stacked cleanly (zero collision)
                                    Positioned(
                                      left: 12,
                                      right: 12,
                                      bottom: 11,
                                      child: Opacity(
                                        opacity: contentOpacity,
                                        child: Transform.translate(
                                          offset: Offset(
                                            delta * 14,
                                            4 * (1.0 - eased),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Row(
                                                children: [
                                                  const Icon(
                                                    Icons.location_on_outlined,
                                                    size: 13,
                                                    color: Color(0xFFD8B872),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Expanded(
                                                    child: Text(
                                                      temple.villageLocation,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        fontFamily: 'Inter',
                                                        fontFamilyFallback:
                                                            kInterFallback,
                                                        fontSize: 11.5,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color:
                                                            Color(0xFFF3ECE0),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 3),
                                              Row(
                                                children: [
                                                  const Icon(
                                                    Icons
                                                        .calendar_today_outlined,
                                                    size: 11.5,
                                                    color: Color(0xFFD8B872),
                                                  ),
                                                  const SizedBox(width: 5),
                                                  Expanded(
                                                    child: Text(
                                                      temple.yearRange,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        fontFamily: 'Inter',
                                                        fontFamilyFallback:
                                                            kInterFallback,
                                                        fontSize: 10.5,
                                                        color:
                                                            Color(0xFFD4CCC0),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                    ),
                  ),
                ),
              ),

              SizedBox(width: isCompact ? 8 : 11),
              _PressableScale(
                onTap: () => _stepCarousel(1),
                child: Container(
                  width: arrowSize,
                  height: arrowSize,
                  decoration: BoxDecoration(
                    color: const Color(0xFF26201A),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFD6BE8E).withValues(alpha: 0.32),
                      width: 1,
                    ),
                  ),
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFFE5CFA4),
                    size: 21,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Fluid Morphing Indicator Dots (wrapped in FittedBox so never overflows)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: _buildFluidIndicators(total),
          ),
          const SizedBox(height: 12),

          // Choreographed Directional Candi Title + Subtitle + Region
          ClipRect(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              switchInCurve: Curves.easeOutQuart,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final isIncoming =
                    child.key == ValueKey<String>(activeTemple.id);
                final offsetBegin = isIncoming
                    ? Offset(0.14 * _slideDirection, 0.0)
                    : Offset(-0.10 * _slideDirection, 0.0);

                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: offsetBegin,
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Column(
                key: ValueKey<String>(activeTemple.id),
                children: [
                  Text(
                    activeTemple.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Lora',
                      fontFamilyFallback: kLoraFallback,
                      fontSize: isCompact ? 21 : 23,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFE5C88F),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    activeTemple.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Lora',
                      fontFamilyFallback: kLoraFallback,
                      fontSize: 12.5,
                      fontStyle: FontStyle.italic,
                      color: Color(0xFFCBBFA9),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 13,
                        color: Color(0xFFB5A895),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          activeTemple.regionLocation,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kInterFallback,
                            fontSize: 11.5,
                            color: Color(0xFFB5A895),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 15),
          Container(
            height: 1,
            width: double.infinity,
            color: const Color(0xFFD6BE8E).withValues(alpha: 0.16),
          ),
          const SizedBox(height: 15),

          // 2 Editorial Feature Cards: Budaya & Sejarah
          ListenableBuilder(
            listenable: _progress,
            builder: (context, _) {
              final readSet = _progress.readSectionsFor(activeTemple.id);
              final readBudaya = readSet.contains('budaya');
              final readSejarah = readSet.contains('sejarah');

              return Row(
                children: [
                  Expanded(
                    child: _buildEditorialFeatureCard(
                      label: 'Budaya',
                      caption: 'Kosmologi & relief',
                      icon: Icons.spa_outlined,
                      isRead: readBudaya,
                      isCompact: isCompact,
                      onTap: () => _openMonograph(
                        activeTemple.id,
                        MonographType.budaya,
                      ),
                    ),
                  ),
                  SizedBox(width: isCompact ? 10 : 12),
                  Expanded(
                    child: _buildEditorialFeatureCard(
                      label: 'Sejarah',
                      caption: 'Kronika & prasasti',
                      icon: Icons.history_edu_outlined,
                      isRead: readSejarah,
                      isCompact: isCompact,
                      onTap: () => _openMonograph(
                        activeTemple.id,
                        MonographType.sejarah,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFluidIndicators(int count) {
    return AnimatedBuilder(
      animation: _carouselController,
      builder: (context, _) {
        double rawMod = _carouselIndex.toDouble();
        if (_carouselController.hasClients &&
            _carouselController.position.haveDimensions) {
          final p = _carouselController.page ?? _initialVirtualPage.toDouble();
          rawMod = ((p % count) + count) % count;
        }

        return Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(count, (i) {
            double dist = (rawMod - i).abs();
            if (dist > count / 2) {
              dist = count - dist;
            }
            final activeAmount = (1.0 - dist.clamp(0.0, 1.0));
            final width = 5.5 + (16.0 * activeAmount);
            final color = Color.lerp(
              const Color(0xFF5D5245),
              const Color(0xFFD8BE8A),
              activeAmount,
            )!;

            return GestureDetector(
              onTap: () => _jumpToTempleIndex(i),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 2.5, vertical: 3),
                child: Container(
                  width: width,
                  height: 5,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildEditorialFeatureCard({
    required String label,
    required String caption,
    required IconData icon,
    required bool isRead,
    required bool isCompact,
    required VoidCallback onTap,
  }) {
    return _PressableScale(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(isCompact ? 12 : 14),
        decoration: BoxDecoration(
          color: const Color(0xFF423930),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isRead
                ? const Color(0xFFD5B87A).withValues(alpha: 0.55)
                : const Color(0xFFD6BE8E).withValues(alpha: 0.26),
            width: 1.0,
          ),
        ),
        child: Stack(
          children: [
            SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2B251F),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFD6BE8E).withValues(alpha: 0.35),
                        width: 0.9,
                      ),
                    ),
                    child: Icon(
                      icon,
                      size: 18,
                      color: const Color(0xFFE5CFA4),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Lora',
                      fontFamilyFallback: kLoraFallback,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFF3ECE0),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    caption,
                    textAlign: TextAlign.center,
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
            Positioned(
              top: 0,
              right: 0,
              child: Icon(
                isRead
                    ? Icons.check_circle_rounded
                    : Icons.north_east_rounded,
                size: 15,
                color: isRead
                    ? const Color(0xFFD5B87A)
                    : const Color(0xFFA99B84),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Bottom Navigation Bar 4 Tab (Home, Jelajah, Kuis, Profile)
  Widget _buildBottomNav(int activeIndex) {
    const double sideMargin = 20;
    const double barHeight = 54;
    const double ringSize = 72;
    const double circleSize = 58;
    const double navHeight = 98;
    const double barBottom = 10;
    const double notchOffsetY = -5;
    const double barTop = navHeight - barBottom - barHeight;

    return Container(
      height: navHeight,
      width: double.infinity,
      color: const Color(0xFF2B2621),
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final barWidth =
                (constraints.maxWidth - sideMargin * 2).clamp(120.0, 500.0);
          final itemWidth = barWidth / _navIcons.length;

          return TweenAnimationBuilder<double>(
            tween: Tween<double>(end: activeIndex.toDouble()),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            builder: (context, t, _) {
              final notchX = itemWidth * (t + 0.5);

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: sideMargin,
                    right: sideMargin,
                    bottom: barBottom,
                    height: barHeight,
                    child: CustomPaint(
                      painter: _NavBarPainter(
                        color: const Color(0xFF433A31),
                        notchX: notchX,
                        notchY: notchOffsetY,
                        notchRadius: ringSize / 2,
                      ),
                      child: Row(
                        children: List.generate(_navIcons.length, (i) {
                          final isSelected = activeIndex == i;
                          return Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _selectTab(i),
                              child: Center(
                                child: AnimatedOpacity(
                                  duration: const Duration(milliseconds: 200),
                                  opacity: isSelected ? 0 : 1,
                                  child: Icon(
                                    _navIcons[i],
                                    size: 25,
                                    color: const Color(0xFFE6D4AE),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                  Positioned(
                    left: sideMargin + notchX - circleSize / 2,
                    top: barTop + notchOffsetY - circleSize / 2,
                    child: IgnorePointer(
                      child: Container(
                        width: circleSize,
                        height: circleSize,
                        decoration: const BoxDecoration(
                          color: Color(0xFFA59678),
                          shape: BoxShape.circle,
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          transitionBuilder: (child, anim) => ScaleTransition(
                            scale: anim,
                            child: FadeTransition(opacity: anim, child: child),
                          ),
                          child: Icon(
                            _navIcons[activeIndex],
                            key: ValueKey(activeIndex),
                            size: 27,
                            color: const Color(0xFF211C18),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
        ),
      ),
    );
  }

  Widget _buildFloatingAiButton() {
    final isBlocked = _isAiBlocked;

    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Tooltip(
        message: isBlocked
            ? 'Asisten AI diblokir saat mengerjakan soal'
            : 'Tanya Asisten AI',
        child: _PressableScale(
          onTap: _openAiScreen,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isBlocked
                      ? const Color(0xFF3E3730)
                      : const Color(0xFFC9AC72),
                  border: Border.all(
                    color: isBlocked
                        ? const Color(0xFF8C7E6A).withValues(alpha: 0.48)
                        : const Color(0xFFE8D3A5).withValues(alpha: 0.65),
                    width: 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.38),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 22,
                  color: isBlocked
                      ? const Color(0xFF8C7E6A)
                      : const Color(0xFF231E18),
                ),
              ),
              if (isBlocked)
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 21,
                    height: 21,
                    decoration: BoxDecoration(
                      color: const Color(0xFF231E18),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFD6BE8E).withValues(alpha: 0.65),
                        width: 1.0,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.lock_rounded,
                      size: 11.5,
                      color: Color(0xFFE0C083),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final safeIndex = _selectedIndex.clamp(0, _navIcons.length - 1);
    final pages = [
      _buildHomePage(),
      JelajahScreen(
        onBackToHome: () => _selectTab(0),
        onGoToQuiz: () => _selectTab(2),
        onOpenTempleHistory: (templeId) =>
            _openMonograph(templeId, MonographType.sejarah),
        isActive: safeIndex == 1,
      ),
      KuisScreen(
        onBackToHome: () => _selectTab(0),
        isTimerPaused: _isQuizLeaveDialogOpen,
        onAnsweringStateChanged: (isAnswering) {
          if (_isQuizInQuestionMode != isAnswering && mounted) {
            setState(() => _isQuizInQuestionMode = isAnswering);
          }
        },
        onHasActiveProgressChanged: (hasProgress) {
          if (_hasActiveQuizProgress != hasProgress && mounted) {
            setState(() => _hasActiveQuizProgress = hasProgress);
          }
        },
      ),
      ProfileScreen(
        onOpenJelajah: () => _selectTab(1),
        onOpenQuiz: () => _selectTab(2),
      ),
    ];

    final shouldGuardQuizBack = safeIndex == 2 && _hasActiveQuizProgress;

    return PopScope(
      canPop: !shouldGuardQuizBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && shouldGuardQuizBack) {
          _selectTab(0);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF2B2621),
        body: pages[safeIndex],
        floatingActionButton: _buildFloatingAiButton(),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        bottomNavigationBar: ColoredBox(
          color: const Color(0xFF2B2621),
          child: SafeArea(top: false, child: _buildBottomNav(safeIndex)),
        ),
      ),
    );
  }
}

class _PressableScale extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _PressableScale({
    required this.child,
    required this.onTap,
  });

  @override
  State<_PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<_PressableScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.965 : 1.0,
        duration: Duration(milliseconds: _pressed ? 90 : 220),
        curve: _pressed ? Curves.easeOut : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

class _NavBarPainter extends CustomPainter {
  final Color color;
  final double notchX;
  final double notchY;
  final double notchRadius;

  _NavBarPainter({
    required this.color,
    required this.notchX,
    required this.notchY,
    required this.notchRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bar = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(size.height / 2),
        ),
      );

    final hole = Path()
      ..addOval(
        Rect.fromCircle(center: Offset(notchX, notchY), radius: notchRadius),
      );

    final path = Path.combine(PathOperation.difference, bar, hole);
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_NavBarPainter old) =>
      old.notchX != notchX ||
      old.notchY != notchY ||
      old.notchRadius != notchRadius ||
      old.color != color;
}
