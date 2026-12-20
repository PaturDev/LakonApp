import 'dart:async';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/candi_3d_data.dart';
import '../../models/candi_monograph_data.dart';
import '../../services/learning_progress_service.dart';
import '../../services/tour_storage.dart';
import '../../services/web_platform_helper.dart';
import '../../widgets/lakon_asset_icon.dart';
import '../../widgets/lakon_avatar.dart';
import '../ai/ai_screen.dart' deferred as ai_feature;
import '../games/permainan_hub_screen.dart';
import '../jelajah/jelajah_screen.dart' deferred as jelajah_feature;
import '../jelajah/temple_3d_view_screen.dart' deferred as temple3d_feature;
import '../jelajah/temple_monograph_picker_screen.dart'
    deferred as monograph_picker_feature;
import '../jelajah/temple_monograph_screen.dart' deferred as monograph_feature;
import '../kuis/kuis_screen.dart' deferred as kuis_feature;
import '../peringkat/peringkat_screen.dart';
import '../profile/profile_screen.dart';
import '../puzzle/candi_puzzle_screen.dart';
import 'widgets/christmas_hero_effects.dart';
import 'widgets/interactive_temple_map_dialog.dart';
import 'widgets/spotlight_tour_overlay.dart';
import 'widgets/streak_calendar_dialog.dart';

const List<String> kLoraFallback = ['Georgia', 'serif'];
const List<String> kInterFallback = ['Roboto', 'sans-serif'];

class HomeScreen extends StatefulWidget {
  @visibleForTesting
  final bool debugForceWeb;

  const HomeScreen({
    super.key,
    @visibleForTesting this.debugForceWeb = false,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  static const List<String> _homeHeroImages = [
    'assets/images/semua/borobudurB.jpeg',
    'assets/images/home/prambananbg.jpeg',
    'assets/images/home/mendutbg.jpeg',
    'assets/images/home/gedongbg.jpeg',
    'assets/images/home/plaosanbg.jpeg',
    'assets/images/home/sewubg.jpeg',
    'assets/images/home/cethobg.jpeg',
    'assets/images/home/sukuhbg.jpeg',
  ];

  static const String _templeMapAsset = 'assets/images/peta_candi_jateng.jpg';

  int _selectedIndex = 0;
  int _tabSlideDirection = 1;
  int _heroImageIndex = 0;
  int _budayaSlideIndex = 0;
  int _sejarahSlideIndex = 3;
  int _threeDSlideIndex = 5;
  bool _didPrecacheHero = false;
  bool _hasActivePuzzleProgress = false;
  bool _isPuzzleLeaveDialogOpen = false;
  bool _showHomeTour = false;

  static const List<String> _tabDestinationLabels = [
    'Beranda',
    'Permainan',
    'Peringkat',
    'Profil Akun',
  ];

  static const List<String> _webTabSlugs = [
    'beranda',
    'permainan',
    'peringkat',
    'profil',
  ];

  static const List<String> _webPageTitles = [
    'LakonApp — Warisan 9 Candi Jawa Tengah',
    'Arena Permainan — LakonApp',
    'Papan Peringkat — LakonApp',
    'Paspor Profil — LakonApp',
  ];

  void _syncWebBrowserState(int index) {
    if (!kIsWeb) return;
    final safe = index.clamp(0, _webTabSlugs.length - 1);
    WebPlatformHelper.setPageTitle(_webPageTitles[safe]);
    WebPlatformHelper.syncTabHash(_webTabSlugs[safe]);
  }

  late final AnimationController _heroBreathController;
  final ScrollController _homeScrollController = ScrollController();
  final GlobalKey _streakBannerKey = GlobalKey();
  final GlobalKey _quickNavKey = GlobalKey();
  final GlobalKey _mapCardKey = GlobalKey();
  final GlobalKey _sectionsGridKey = GlobalKey();
  final GlobalKey _permainanNavKey = GlobalKey();
  final GlobalKey _aiFabKey = GlobalKey();
  Timer? _heroFadeTimer;
  Timer? _budayaSlideTimer;
  Timer? _sejarahSlideTimer;
  Timer? _threeDSlideTimer;

  final LearningProgressService _progress = LearningProgressService.instance;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool get _isWebUi => kIsWeb || widget.debugForceWeb;

  @override
  void initState() {
    super.initState();

    _heroBreathController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    );
    if (!kIsWeb) {
      _heroBreathController.repeat(reverse: true);
    }

    _startHeroFadeSlideshow();
    _startSectionSlideshows();
    _progress.ensureGameProgressLoaded();
    _progress.syncWithSupabaseIfLoggedIn();
    _progress.refreshLeaderboard();
    if (kIsWeb) {
      final hashTab =
          WebPlatformHelper.initialTabIndexFromHash(_webTabSlugs);
      if (hashTab != null && hashTab != _selectedIndex) {
        _selectedIndex = hashTab;
      }
      _syncWebBrowserState(_selectedIndex);
    }
    _checkAndStartFirstTimeTour();
  }

  bool _showWelcomeOnboarding = false;

  Future<void> _checkAndStartFirstTimeTour() async {
    final seenOnboarding = await TourStorage.hasSeenWelcomeOnboarding();
    if (seenOnboarding || !mounted) return;
    await Future<void>.delayed(const Duration(milliseconds: 280));
    if (!mounted || _selectedIndex != 0) return;
    setState(() => _showWelcomeOnboarding = true);
  }

  Future<void> _dismissWelcomeOnboarding() async {
    if (_showWelcomeOnboarding) {
      setState(() => _showWelcomeOnboarding = false);
    }
    await TourStorage.markWelcomeOnboardingSeen();
  }

  Widget _buildWelcomeOnboardingOverlay() {
    final size = MediaQuery.sizeOf(context);
    final useWebImage =
        size.width >= 760 || size.width > size.height * 1.12;
    final imageAsset = useWebImage
        ? 'assets/images/onboarding_web.webp'
        : 'assets/images/onboarding_mobile.webp';
    final maxW = useWebImage
        ? (size.width * 0.80).clamp(280.0, 820.0)
        : (size.width * 0.86).clamp(220.0, 390.0);
    final maxH = (size.height * (useWebImage ? 0.82 : 0.80)).clamp(220.0, 760.0);
    final aspectRatio = useWebImage ? (16.0 / 9.0) : (9.0 / 16.0);
    double cardW = maxW;
    double cardH = cardW / aspectRatio;
    if (cardH > maxH) {
      cardH = maxH;
      cardW = cardH * aspectRatio;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _dismissWelcomeOnboarding,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: ColoredBox(
          color: const Color(0x8F181410),
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: SizedBox(
                width: cardW,
                height: cardH,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.45),
                        blurRadius: 28,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ColoredBox(
                          color: const Color(0xFFF3E4BF),
                          child: Image.asset(
                            imageAsset,
                            fit: BoxFit.cover,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                        Positioned(
                          top: 10,
                          right: 10,
                          child: Semantics(
                            button: true,
                            label: 'Tutup sambutan DiLakon',
                            child: MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: Material(
                                color: const Color(0xDE2B2621),
                                shape: const CircleBorder(),
                                child: InkWell(
                                  key: const ValueKey(
                                    'welcome_onboarding_close_btn',
                                  ),
                                  customBorder: const CircleBorder(),
                                  onTap: _dismissWelcomeOnboarding,
                                  child: const SizedBox(
                                    width: 36,
                                    height: 36,
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 20,
                                      color: Color(0xFFF3ECE0),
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
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _startHomeTourManual() {
    HapticFeedback.selectionClick();
    if (_selectedIndex != 0) {
      setState(() => _selectedIndex = 0);
    }
    if (_homeScrollController.hasClients && _homeScrollController.offset > 0) {
      _homeScrollController.jumpTo(0);
    }
    setState(() => _showHomeTour = true);
  }

  void _completeHomeTour() {
    TourStorage.markHomeTourSeen();
    if (!mounted) return;
    setState(() => _showHomeTour = false);
    if (_homeScrollController.hasClients && _homeScrollController.offset > 0) {
      _homeScrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
      );
    }
  }

  bool get _isWideWebNav {
    if (!mounted) return false;
    return MediaQuery.sizeOf(context).width >= 760;
  }

  List<SpotlightTourStep> get _homeTourSteps {
    final navShape =
        _isWideWebNav ? SpotlightShape.roundedRect : SpotlightShape.circle;
    return [
      SpotlightTourStep(
        targetKey: _streakBannerKey,
        badge: 'Streak Harian',
        icon: Icons.local_fire_department_rounded,
        title: 'Api & Kalender Harian',
        description:
            'Buka LakonApp setiap hari saat sudah login agar api menyala merah di kalender. Ketuk kotak ini untuk membuka kalender harianmu.',
      ),
      SpotlightTourStep(
        targetKey: _quickNavKey,
        badge: 'Menu Utama',
        icon: Icons.grid_view_rounded,
        title: 'Budaya, Sejarah, 3D & Kuis',
        description:
            'Akses cepat seluruh fitur pembelajaran candi: baca Budaya & Sejarah, eksplorasi model 3D & bilik arca, hingga uji wawasan lewat Kuis.',
      ),
      SpotlightTourStep(
        targetKey: _sectionsGridKey,
        badge: 'Sorotan Langsung',
        icon: Icons.auto_awesome_mosaic_outlined,
        title: 'Budaya, Sejarah, 3D & Tes',
        description:
            'Ketuk salah satu kartu untuk langsung menuju materi Budaya, Sejarah, atau model 3D candi yang sedang tampil pada animasi, serta Tes Kemampuan Kuis.',
      ),
      SpotlightTourStep(
        targetKey: _mapCardKey,
        badge: 'Peta Interaktif',
        title: 'Peta 9 Candi Jawa Tengah',
        description:
            'Ketuk peta untuk memperbesar dan melihat persebaran 9 candi bersejarah mulai dari Borobudur hingga Candi Cetho.',
      ),
      SpotlightTourStep(
        targetKey: _permainanNavKey,
        badge: 'Mini Game',
        icon: Icons.sports_esports_outlined,
        title: 'Arena Permainan',
        description:
            'Buka menu Permainan untuk menjalankan Misi Harian, Puzzle Foto Candi 4×4, serta Memory Candi Nusantara.',
        shape: navShape,
        padding: _isWideWebNav ? 6 : 10,
        scrollIntoView: false,
      ),
      SpotlightTourStep(
        targetKey: _aiFabKey,
        badge: 'Tanya AI',
        icon: Icons.auto_awesome_rounded,
        title: 'Asisten AI Laras',
        description:
            'Punya pertanyaan soal relief, arca, atau sejarah candi? Ketuk tombol emas ini kapan saja untuk bertanya langsung.',
        shape: SpotlightShape.circle,
        padding: 8,
        scrollIntoView: false,
      ),
    ];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didPrecacheHero) {
      _didPrecacheHero = true;
      if (kIsWeb) {
        // Di Flutter Web (terutama HP), hindari memuat semua 9 foto resolusi penuh
        // sekaligus ke RAM/GPU saat boot agar browser tidak kehabisan memori.
        precacheImage(
          ResizeImage(AssetImage(_homeHeroImages.first), width: 960),
          context,
        );
        precacheImage(const AssetImage(_templeMapAsset), context);
        final isWide = MediaQuery.sizeOf(context).width >= 760;
        if (isWide && _selectedIndex == 0 && !_heroBreathController.isAnimating) {
          _heroBreathController.repeat(reverse: true);
        }
      } else {
        for (final assetPath in _homeHeroImages) {
          precacheImage(AssetImage(assetPath), context);
        }
        precacheImage(const AssetImage(_templeMapAsset), context);
      }
    }
  }

  @override
  void dispose() {
    _heroFadeTimer?.cancel();
    _budayaSlideTimer?.cancel();
    _sejarahSlideTimer?.cancel();
    _threeDSlideTimer?.cancel();
    _heroBreathController.dispose();
    _homeScrollController.dispose();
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

  void _startSectionSlideshows() {
    final monographCount = CandiMonograph.list.length;
    final model3dCount = Candi3DItem.list.length;

    _budayaSlideTimer?.cancel();
    _budayaSlideTimer = Timer.periodic(const Duration(seconds: 7), (_) {
      if (!mounted || _selectedIndex != 0 || monographCount <= 1) return;
      setState(() {
        _budayaSlideIndex = (_budayaSlideIndex + 1) % monographCount;
      });
    });

    _sejarahSlideTimer?.cancel();
    _sejarahSlideTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (!mounted || _selectedIndex != 0 || monographCount <= 1) return;
      setState(() {
        _sejarahSlideIndex = (_sejarahSlideIndex + 1) % monographCount;
      });
    });

    _threeDSlideTimer?.cancel();
    _threeDSlideTimer = Timer.periodic(const Duration(milliseconds: 7500), (_) {
      if (!mounted || _selectedIndex != 0 || model3dCount <= 1) return;
      setState(() {
        _threeDSlideIndex = (_threeDSlideIndex + 1) % model3dCount;
      });
    });
  }

  Future<void> _selectTab(int index) async {
    final nextIndex = index.clamp(0, _navTabCount - 1);
    if (nextIndex == _selectedIndex) return;

    if (_selectedIndex == 1 && _hasActivePuzzleProgress && nextIndex != 1) {
      if (_isPuzzleLeaveDialogOpen) return;
      HapticFeedback.mediumImpact();
      setState(() => _isPuzzleLeaveDialogOpen = true);
      final shouldLeave = await showLeavePuzzleConfirmationDialog(
        context,
        destinationLabel: 'Keluar ke ${_tabDestinationLabels[nextIndex]}',
        title: 'Keluar dari Permainan?',
        description:
            'Ronde permainan sedang berlangsung. Jika keluar sekarang, progres ronde dan timer akan diulang dari awal.',
        continueLabel: 'Lanjutkan Bermain',
      );
      if (!mounted) return;
      setState(() => _isPuzzleLeaveDialogOpen = false);
      if (!shouldLeave) return;
    }

    HapticFeedback.selectionClick();
    setState(() {
      _tabSlideDirection = nextIndex >= _selectedIndex ? 1 : -1;
      _selectedIndex = nextIndex;
      _hasActivePuzzleProgress = false;
    });
    _syncWebBrowserState(nextIndex);
    if (kIsWeb) {
      final isWide = MediaQuery.sizeOf(context).width >= 760;
      if (nextIndex == 0 && isWide) {
        if (!_heroBreathController.isAnimating) {
          _heroBreathController.repeat(reverse: true);
        }
      } else if (_heroBreathController.isAnimating) {
        _heroBreathController.stop();
      }
    }
  }

  bool _isOpeningDeferredRoute = false;

  Future<void> _pushDeferredRoute(
    Future<void> Function() loadLibrary,
    Widget Function() pageBuilder, {
    bool modalSlideUp = false,
  }) async {
    if (_isOpeningDeferredRoute) return;
    _isOpeningDeferredRoute = true;
    HapticFeedback.lightImpact();
    try {
      await loadLibrary();
      if (!mounted) return;
      await Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: Duration(milliseconds: modalSlideUp ? 360 : 340),
          reverseTransitionDuration:
              Duration(milliseconds: modalSlideUp ? 280 : 250),
          pageBuilder: (context, animation, secondaryAnimation) =>
              pageBuilder(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            if (modalSlideUp) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.0, 1.0),
                  end: Offset.zero,
                ).animate(curved),
                child: FadeTransition(
                  opacity: Tween<double>(begin: 0.85, end: 1.0).animate(
                    CurvedAnimation(parent: animation, curve: Curves.easeOut),
                  ),
                  child: child,
                ),
              );
            }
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
    } finally {
      _isOpeningDeferredRoute = false;
    }
  }

  void _openMonographPicker(MonographType type) {
    _pushDeferredRoute(
      monograph_picker_feature.loadLibrary,
      () => monograph_picker_feature.TempleMonographPickerScreen(type: type),
    );
  }

  void _openMonograph(String templeId, MonographType type) {
    _pushDeferredRoute(
      monograph_feature.loadLibrary,
      () => monograph_feature.TempleMonographScreen(
        initialTempleId: templeId,
        type: type,
      ),
    );
  }

  void _openJelajahScreen() {
    _pushDeferredRoute(
      jelajah_feature.loadLibrary,
      () => jelajah_feature.JelajahScreen(
        showBackButton: true,
        onBackToHome: () => Navigator.maybePop(context),
        onGoToQuiz: () => _pushDeferredRoute(
          kuis_feature.loadLibrary,
          () => kuis_feature.KuisScreen(
            showBackButtonOnStart: true,
            onOpenLeaderboard: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
              _selectTab(2);
            },
          ),
        ),
        onOpenTempleHistory: (templeId) =>
            _openMonograph(templeId, MonographType.sejarah),
      ),
    );
  }

  void _openKuisScreen() {
    _pushDeferredRoute(
      kuis_feature.loadLibrary,
      () => kuis_feature.KuisScreen(
        showBackButtonOnStart: true,
        onOpenLeaderboard: () {
          Navigator.of(context).maybePop();
          _selectTab(2);
        },
      ),
    );
  }

  void _openAiScreen() {
    _pushDeferredRoute(
      ai_feature.loadLibrary,
      () => ai_feature.AIScreen(),
      modalSlideUp: true,
    );
  }

  static const int _navTabCount = 4;

  Widget _buildNavTabIcon(
    int index, {
    required double size,
    required Color color,
    Key? key,
  }) {
    if (index == 0) {
      return LakonAssetIcon(
        LakonAssetIcon.home,
        key: key,
        size: size * 0.84,
        color: color,
      );
    }
    final IconData iconData;
    switch (index) {
      case 1:
        iconData = Icons.sports_esports_outlined;
      case 2:
        iconData = Icons.leaderboard_outlined;
      default:
        iconData = Icons.person_outline_rounded;
    }
    return Icon(
      iconData,
      key: key,
      size: size,
      color: color,
    );
  }

  // ===========================================================================
  // HOME PAGE (RESPONSIVE MOBILE 1-COL & DESKTOP WEB 2-COL)
  // ===========================================================================
  Widget _buildHomePage({required bool useTopNav}) {
    final useWebHeader = useTopNav || _isWebUi;
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: const Color(0xFF2B2621),
      child: SafeArea(
        top: !useWebHeader,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final isDesktop = width >= 960;
            final isTablet = width >= 640 && !isDesktop;
            final isCompact = width < 375;
            final isLarge = width >= 400 || height >= 760;
            final horizontalPad = isDesktop
                ? 32.0
                : (isTablet ? 24.0 : (isCompact ? 14.0 : (isLarge ? 20.0 : 18.0)));
            final maxContentWidth = isDesktop
                ? 1680.0
                : double.infinity;
            final heroHeight = isDesktop
                ? (height * 0.28).clamp(200.0, 250.0)
                : (isTablet
                    ? 228.0
                    : (height * 0.25)
                        .clamp(isCompact ? 184.0 : 198.0, 242.0));

            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxContentWidth),
                child: ListView(
                  controller: _homeScrollController,
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    horizontalPad,
                    useTopNav ? 18 : 10,
                    horizontalPad,
                    32,
                  ),
                  children: [
                    // 1. Header Sambutan Home (Avatar + Welcome back, Nama + Bagaimana kabarmu hari ini?)
                    _buildHomeGreetingHeader(
                      isCompact: isCompact,
                      isDesktop: isDesktop,
                    ),
                    SizedBox(height: isDesktop ? 18 : 14),

                    // 2. Living Hero Banner
                    _buildHeroBanner(
                      isCompact: isCompact,
                      height: heroHeight,
                    ),
                    SizedBox(height: isDesktop ? 18 : 14),

                    if (isChristmasSeasonNow()) ...[
                      ChristmasSnowCap(
                        borderRadius: 8,
                        height: 11,
                        variant: 0,
                        child: ChristmasPlaosanHighlightCard(
                          isCompact: isCompact,
                          onTap: () =>
                              _openMonograph('plaosan', MonographType.budaya),
                        ),
                      ),
                      SizedBox(height: isDesktop ? 18 : 14),
                    ],

                    if (isDesktop) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 50,
                            child: Column(
                              children: [
                                KeyedSubtree(
                                  key: _streakBannerKey,
                                  child: _buildStreakBannerCard(
                                    isCompact: false,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                KeyedSubtree(
                                  key: _quickNavKey,
                                  child: _buildQuickFeatureNav(
                                    isCompact: false,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                KeyedSubtree(
                                  key: _mapCardKey,
                                  child: ChristmasSnowCap(
                                    borderRadius: 8,
                                    height: 11,
                                    variant: 2,
                                    child: _buildTempleMapCard(
                                      isCompact: false,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            flex: 50,
                            child: KeyedSubtree(
                              key: _sectionsGridKey,
                              child: _buildHomeSectionsGrid(
                                isCompact: false,
                                isDesktop: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      // 2.5. Kotak Panjang Api Streak Harian
                      KeyedSubtree(
                        key: _streakBannerKey,
                        child: _buildStreakBannerCard(isCompact: isCompact),
                      ),
                      const SizedBox(height: 18),

                      // 2.6. 4 Nav Sejajar (Budaya, Sejarah, 3D, Kuis)
                      KeyedSubtree(
                        key: _quickNavKey,
                        child: _buildQuickFeatureNav(isCompact: isCompact),
                      ),
                      const SizedBox(height: 20),

                      // 3. 4 Sections Staggered Grid di atas Peta (Budaya, Sejarah, 3D, Tes Kemampuan)
                      KeyedSubtree(
                        key: _sectionsGridKey,
                        child: _buildHomeSectionsGrid(
                          isCompact: isCompact,
                          isDesktop: false,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 4. Peta Persebaran 9 Candi Jawa Tengah
                      KeyedSubtree(
                        key: _mapCardKey,
                        child: ChristmasSnowCap(
                          borderRadius: 8,
                          height: 11,
                          variant: 2,
                          child: _buildTempleMapCard(isCompact: isCompact),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHomeGreetingHeader({
    required bool isCompact,
    required bool isDesktop,
  }) {
    return ListenableBuilder(
      listenable: _progress,
      builder: (context, _) {
        final avatarUrl = _progress.avatarUrl;
        final userName = _progress.userName.trim().isEmpty
            ? 'Penjelajah'
            : _progress.userName.trim();
        final avatarSide = isCompact ? 38.0 : 42.0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (!_isWebUi) ...[
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: _PressableScale(
                      onTap: () => _selectTab(3),
                      child: LakonAvatar(
                        avatarUrl: avatarUrl,
                        initials: _progress.initials,
                        size: avatarSide,
                        backgroundColor: const Color(0xFF383129),
                        textColor: const Color(0xFFE5CFA4),
                        fontSize: 14,
                        shape: BoxShape.rectangle,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _isWebUi ? 'Selamat datang kembali,' : 'Welcome back,',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: kInterFallback,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFFCBBFA9),
                              ),
                            ),
                          ),
                          if (isChristmasSeasonNow()) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3.5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2D3A31),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 11,
                                    color: Color(0xFFEAD6A4),
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'EDISI NATAL',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontFamilyFallback: kInterFallback,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.45,
                                      color: Color(0xFFEAD6A4),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        userName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: kInterFallback,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                          color: Color(0xFFE8C868),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: isCompact ? 12 : 14),
            Text(
              isChristmasSeasonNow()
                  ? 'Selamat Natal, bagaimana kabarmu?'
                  : 'Bagaimana kabarmu hari ini?',
              style: TextStyle(
                fontFamily: 'Lora',
                fontFamilyFallback: kLoraFallback,
                fontSize: isCompact ? 23 : (isDesktop ? 28 : 25.5),
                fontWeight: FontWeight.w700,
                height: 1.18,
                color: const Color(0xFFF3ECE0),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Baris 4 navigasi sejajar di bawah Api Streak (Budaya, Sejarah, 3D, Kuis).
  Widget _buildQuickFeatureNav({required bool isCompact}) {
    final gap = isCompact ? 11.0 : 14.0;
    return Row(
      children: [
        Expanded(
          child: _buildQuickNavItem(
            label: 'Budaya',
            assetPath: LakonAssetIcon.budaya,
            isCompact: isCompact,
            onTap: () => _openMonographPicker(MonographType.budaya),
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: _buildQuickNavItem(
            label: 'Sejarah',
            assetPath: LakonAssetIcon.sejarah,
            isCompact: isCompact,
            onTap: () => _openMonographPicker(MonographType.sejarah),
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: _buildQuickNavItem(
            label: '3D',
            assetPath: LakonAssetIcon.threeD,
            isCompact: isCompact,
            onTap: _openJelajahScreen,
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: _buildQuickNavItem(
            label: 'Kuis',
            assetPath: LakonAssetIcon.quiz,
            isCompact: isCompact,
            onTap: _openKuisScreen,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickNavItem({
    required String label,
    required String assetPath,
    required bool isCompact,
    required VoidCallback onTap,
  }) {
    final iconBoxSize = isCompact ? 34.0 : 38.0;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: _PressableScale(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: 6,
            vertical: isCompact ? 12 : 14,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF342D26),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: iconBoxSize,
                height: iconBoxSize,
                decoration: BoxDecoration(
                  color: const Color(0xFF28221D),
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: LakonAssetIcon(
                  assetPath,
                  size: isCompact ? 18 : 20,
                  color: const Color(0xFFD8BA73),
                ),
              ),
              SizedBox(height: isCompact ? 7 : 9),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: kInterFallback,
                  fontSize: isCompact ? 11 : 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFF3ECE0),
                ),
              ),
            ],
          ),
        ),
      ),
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
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: ColoredBox(
          color: const Color(0xFF1B1612),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Subtle slow Ken-Burns motion (nonaktif di HP Web untuk hemat GPU/RAM) + Fade-In / Fade-Out Candi Home Images
              Builder(
                builder: (context) {
                  final switcher = AnimatedSwitcher(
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
                      cacheWidth: kIsWeb ? 960 : null,
                      gaplessPlayback: true,
                      errorBuilder: (_, _, _) =>
                          Container(color: const Color(0xFF1B1612)),
                    ),
                  );

                  if (kIsWeb && MediaQuery.sizeOf(context).width < 760) {
                    return switcher;
                  }

                  return AnimatedBuilder(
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
                    child: switcher,
                  );
                },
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

              if (isChristmasSeasonNow())
                Positioned.fill(
                  child: ChristmasHeroParticles(active: _selectedIndex == 0),
                ),

          // Top badges (Flexible so they NEVER overflow on narrow viewports)
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Row(
              children: [
                if (isChristmasSeasonNow())
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2B3D32).withValues(alpha: 0.90),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.park_outlined,
                              size: 12,
                              color: Color(0xFFEAD6A4),
                            ),
                            SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                'Natal & Akhir Tahun',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontFamilyFallback: kInterFallback,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFF3ECE0),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  const Spacer(),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF26201B).withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(6),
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
                if (isChristmasSeasonNow()) ...[
                  const SizedBox(height: 3),
                  const Text(
                    'Harmoni Cahaya Nusantara · Desember',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kInterFallback,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFFDCD3C2),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
        ),
      ),
    );
  }

  void _openStreakCalendar() {
    HapticFeedback.selectionClick();
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.78),
      builder: (_) => const StreakCalendarDialog(),
    );
  }

  /// Kotak panjang status Api Streak Harian (ketuk untuk membuka Kalender Api).
  Widget _buildStreakBannerCard({required bool isCompact}) {
    return ListenableBuilder(
      listenable: _progress,
      builder: (context, _) {
        final isLit = _progress.isStreakFlameLit;
        final streak = _progress.dailyPuzzleStreak;

        return MouseRegion(
          cursor: SystemMouseCursors.click,
          child: _PressableScale(
            onTap: _openStreakCalendar,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 12 : 14,
                vertical: isCompact ? 11 : 12,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF342D26),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Container(
                    width: isCompact ? 38 : 42,
                    height: isCompact ? 38 : 42,
                    decoration: BoxDecoration(
                      color: isLit
                          ? const Color(0xFF4F221C)
                          : const Color(0xFF26201A),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      isLit
                          ? Icons.local_fire_department_rounded
                          : Icons.local_fire_department_outlined,
                      size: isCompact ? 20 : 22,
                      color: isLit
                          ? const Color(0xFFFF5938)
                          : const Color(0xFF6D6257),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isLit ? 'Api Menyala' : 'Api Belum Menyala',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Lora',
                            fontFamilyFallback: kLoraFallback,
                            fontSize: isCompact ? 14.5 : 15.5,
                            fontWeight: FontWeight.w700,
                            color: isLit
                                ? const Color(0xFFF3ECE0)
                                : const Color(0xFFB5A895),
                          ),
                        ),
                        const SizedBox(height: 1),
                        const Text(
                          'Ketuk untuk lihat api',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kInterFallback,
                            fontSize: 10.5,
                            color: Color(0xFFCBBBA2),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isLit
                          ? const Color(0xFF40201B)
                          : const Color(0xFF26201A),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      isLit ? '$streak Hari' : '0 Hari',
                      style: TextStyle(
                        fontFamily: 'Lora',
                        fontFamilyFallback: kLoraFallback,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: isLit
                            ? const Color(0xFFFF967D)
                            : const Color(0xFF8C8072),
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
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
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
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(width: 4),
                        Text(
                          'Buka Peta',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kInterFallback,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFEADBC0),
                          ),
                        ),
                        SizedBox(width: 3),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 11.5,
                          color: Color(0xFFE0C083),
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
                borderRadius: BorderRadius.circular(4),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: AspectRatio(
                  aspectRatio: TempleMapPin.mapAspectRatio,
                  child: LayoutBuilder(
                    builder: (context, mapBox) {
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            _templeMapAsset,
                            fit: BoxFit.cover,
                            cacheWidth: kIsWeb ? 1024 : null,
                            errorBuilder: (_, _, _) => Container(
                              color: const Color(0xFF1B1612),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.public_outlined,
                                color: Color(0xFF8C7E6A),
                                size: 32,
                              ),
                            ),
                          ),
                          ...TempleMapPin.all.map((pin) {
                            return Positioned(
                              left: pin.nx * mapBox.maxWidth - 4.5,
                              top: pin.ny * mapBox.maxHeight - 4.5,
                              child: Container(
                                width: 9,
                                height: 9,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFFE8C868),
                                  border: Border.all(
                                    color: const Color(0xFF1E1813),
                                    width: 1.4,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.55),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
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
    );
  }

  void _open3DFromMap(Candi3DItem item) {
    _pushDeferredRoute(
      temple3d_feature.loadLibrary,
      () => temple3d_feature.Temple3DViewScreen(temple: item),
    );
  }

  void _openFullMapViewer() {
    HapticFeedback.selectionClick();
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.9),
      builder: (_) => InteractiveTempleMapDialog(
        mapAssetPath: _templeMapAsset,
        onOpenMonograph: _openMonograph,
        onOpen3D: _open3DFromMap,
      ),
    );
  }

  /// 4 Sections Staggered Masonry Grid 2 Kolom di atas Peta (tanpa ikon love):
  /// Kolom Kiri  : 1. Budaya (kartu lebih tinggi) + 3. Model 3D
  /// Kolom Kanan : 2. Sejarah (kartu lebih ringkas agar bergeser naik/staggered) + 4. Tes Kemampuan (Quiz)
  /// Klik kartu mengarah LANGSUNG ke candi yang sedang tampil pada animasinya.
  Widget _buildHomeSectionsGrid({
    required bool isCompact,
    bool isDesktop = false,
  }) {
    final monographs = CandiMonograph.list;
    final models3d = Candi3DItem.list;
    final activeBudaya = monographs[_budayaSlideIndex % monographs.length];
    final activeSejarah = monographs[_sejarahSlideIndex % monographs.length];
    final active3D = models3d[_threeDSlideIndex % models3d.length];
    final gap = isCompact ? 10.0 : 12.0;
    const syncFadeDuration = Duration(milliseconds: 950);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  ChristmasSnowCap(
                    borderRadius: 6,
                    height: 10,
                    variant: 1,
                    child: _buildMosaicSectionCard(
                      isCompact: isCompact,
                      imageAspectRatio: isDesktop
                          ? 1.34
                          : (isCompact ? 1.08 : 1.15),
                      caption: 'Budaya',
                      title: 'Budaya\n${activeBudaya.name}',
                      actionLabel: 'Baca budaya',
                      titleMaxLines: 2,
                      animateTitle: true,
                      onTap: () => _openMonograph(
                        activeBudaya.id,
                        MonographType.budaya,
                      ),
                      visual: _buildSlowFadingPhotoVisual(
                        assetPath: activeBudaya.imageAsset,
                        duration: syncFadeDuration,
                        cacheWidth: 540,
                      ),
                    ),
                  ),
                  SizedBox(height: gap),
                  _buildMosaicSectionCard(
                    isCompact: isCompact,
                    imageAspectRatio: isDesktop
                        ? 1.50
                        : (isCompact ? 1.32 : 1.38),
                    caption: 'Jelajah 3D',
                    title: '3D ${active3D.name}',
                    actionLabel: 'Lihat model 3D',
                    titleMaxLines: 1,
                    animateTitle: true,
                    onTap: () => _open3DFromMap(active3D),
                    visual: _buildSlowFading3DVisual(
                      assetPath: active3D.imageUrl,
                      duration: syncFadeDuration,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: gap),
            Expanded(
              child: Column(
                children: [
                  _buildMosaicSectionCard(
                    isCompact: isCompact,
                    imageAspectRatio: isDesktop
                        ? 1.58
                        : (isCompact ? 1.38 : 1.46),
                    caption: 'Sejarah',
                    title: 'Sejarah ${activeSejarah.shortName}',
                    actionLabel: 'Baca sejarah',
                    titleMaxLines: 1,
                    animateTitle: true,
                    onTap: () => _openMonograph(
                      activeSejarah.id,
                      MonographType.sejarah,
                    ),
                    visual: _buildSlowFadingPhotoVisual(
                      assetPath: activeSejarah.imageAsset,
                      duration: syncFadeDuration,
                      cacheWidth: 540,
                    ),
                  ),
                  SizedBox(height: gap),
                  _buildMosaicSectionCard(
                    isCompact: isCompact,
                    imageAspectRatio: isDesktop
                        ? 1.28
                        : (isCompact ? 1.04 : 1.10),
                    caption: '10 Soal · Uji Wawasan',
                    title: 'Tes Kemampuan\nKuis Candi',
                    actionLabel: 'Mulai kuis',
                    titleMaxLines: 2,
                    animateTitle: false,
                    onTap: _openKuisScreen,
                    visual: _buildQuizSectionVisual(isCompact: isCompact),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMosaicSectionCard({
    required bool isCompact,
    required double imageAspectRatio,
    required Widget visual,
    required String caption,
    required String title,
    required String actionLabel,
    required int titleMaxLines,
    required bool animateTitle,
    required VoidCallback onTap,
  }) {
    final titleStyle = TextStyle(
      fontFamily: 'Lora',
      fontFamilyFallback: kLoraFallback,
      fontSize: isCompact ? 14.5 : 15.5,
      fontWeight: FontWeight.w700,
      height: 1.22,
      color: const Color(0xFFF3ECE0),
    );

    final Widget titleWidget = Text(
      title,
      key: ValueKey<String>(title),
      maxLines: titleMaxLines,
      overflow: TextOverflow.ellipsis,
      style: titleStyle,
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: _PressableScale(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF342D26),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  isCompact ? 6 : 7,
                  isCompact ? 6 : 7,
                  isCompact ? 6 : 7,
                  0,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: AspectRatio(
                    aspectRatio: imageAspectRatio,
                    child: visual,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  isCompact ? 10 : 12,
                  isCompact ? 9 : 10,
                  isCompact ? 10 : 12,
                  isCompact ? 11 : 13,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFCBBFA9),
                      ),
                    ),
                    const SizedBox(height: 3),
                    if (animateTitle)
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 950),
                        reverseDuration: const Duration(milliseconds: 950),
                        switchInCurve: Curves.easeInOutCubic,
                        switchOutCurve: Curves.easeInOutCubic,
                        layoutBuilder: (currentChild, previousChildren) {
                          return Stack(
                            alignment: Alignment.topLeft,
                            children: [
                              ...previousChildren,
                              ?currentChild,
                            ],
                          );
                        },
                        child: titleWidget,
                      )
                    else
                      titleWidget,
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            actionLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: kInterFallback,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFD5B87A),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 13,
                          color: Color(0xFFD5B87A),
                        ),
                      ],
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

  Widget _buildSlowFadingPhotoVisual({
    required String assetPath,
    required Duration duration,
    required int cacheWidth,
  }) {
    return ColoredBox(
      color: const Color(0xFF1B1612),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedSwitcher(
            duration: duration,
            reverseDuration: duration,
            switchInCurve: Curves.easeInOutSine,
            switchOutCurve: Curves.easeInOutSine,
            layoutBuilder: (currentChild, previousChildren) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  ...previousChildren,
                  ?currentChild,
                ],
              );
            },
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: child,
            ),
            child: Image.asset(
              assetPath,
              key: ValueKey<String>(assetPath),
              fit: BoxFit.cover,
              cacheWidth: kIsWeb ? cacheWidth : null,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) =>
                  Container(color: const Color(0xFF2B241D)),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  const Color(0xFF181410).withValues(alpha: 0.45),
                ],
                stops: const [0.55, 1.0],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlowFading3DVisual({
    required String assetPath,
    required Duration duration,
  }) {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.05),
          radius: 0.88,
          colors: [
            Color(0xFF473B2E),
            Color(0xFF26201A),
            Color(0xFF181410),
          ],
          stops: [0.0, 0.58, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Align(
            alignment: const Alignment(0, 0.68),
            child: Container(
              width: 82,
              height: 14,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.55),
                    blurRadius: 14,
                    spreadRadius: 3,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: AnimatedSwitcher(
              duration: duration,
              reverseDuration: duration,
              switchInCurve: Curves.easeInOutSine,
              switchOutCurve: Curves.easeInOutSine,
              layoutBuilder: (currentChild, previousChildren) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    ...previousChildren,
                    ?currentChild,
                  ],
                );
              },
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: child,
              ),
              child: Image.asset(
                assetPath,
                key: ValueKey<String>(assetPath),
                fit: BoxFit.contain,
                cacheWidth: kIsWeb ? 420 : null,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const Center(
                  child: LakonAssetIcon(
                    LakonAssetIcon.threeD,
                    size: 34,
                    color: Color(0xFFE8C868),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizSectionVisual({required bool isCompact}) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF4C3F30),
            Color(0xFF2D251C),
            Color(0xFF1A1511),
          ],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: 0.22,
            child: Image.asset(
              'assets/images/home/prambananbg.jpeg',
              fit: BoxFit.cover,
              cacheWidth: kIsWeb ? 420 : null,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 0.92,
                colors: [
                  const Color(0xFFE8C868).withValues(alpha: 0.14),
                  const Color(0xFF181410).withValues(alpha: 0.55),
                ],
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: isCompact ? 42 : 48,
                  height: isCompact ? 42 : 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF251F19).withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: LakonAssetIcon(
                    LakonAssetIcon.quiz,
                    size: isCompact ? 20 : 23,
                    color: const Color(0xFFE8C868),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1F1A15).withValues(alpha: 0.86),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'KUIS · 05:00',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kInterFallback,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                      color: Color(0xFFE8C868),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Bottom Navigation Bar 3 Tab (Beranda, Permainan, Profil)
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
          final itemWidth = barWidth / _navTabCount;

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
                        children: List.generate(_navTabCount, (i) {
                          final isSelected = activeIndex == i;
                          final GlobalKey? navItemKey =
                              i == 1 ? _permainanNavKey : null;
                          return Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _selectTab(i),
                              child: Center(
                                child: SizedBox(
                                  key: navItemKey,
                                  width: 44,
                                  height: 44,
                                  child: Center(
                                    child: AnimatedOpacity(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      opacity: isSelected ? 0 : 1,
                                      child: _buildNavTabIcon(
                                        i,
                                        size: 25,
                                        color: const Color(0xFFE6D4AE),
                                      ),
                                    ),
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
                          child: _buildNavTabIcon(
                            activeIndex,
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
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Tooltip(
        message: 'Tanya Asisten AI',
        child: _PressableScale(
          onTap: _openAiScreen,
          child: AnimatedContainer(
            key: _aiFabKey,
            duration: const Duration(milliseconds: 220),
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFC9AC72),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.38),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 22,
              color: Color(0xFF231E18),
            ),
          ),
        ),
      ),
    );
  }

  static const List<String> _webNavLabels = [
    'Beranda',
    'Permainan',
    'Peringkat',
  ];

  /// Navigasi Atas bergaya Web/Desktop saat lebar layar >= 760px
  /// (otomatis padat di Tablet 760–959px & lega di PC >= 960px).
  Widget _buildWebTopNav(int activeIndex) {
    final screenW = MediaQuery.sizeOf(context).width;
    final isCompactTopNav = screenW < 940;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF231E19),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1680),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isCompactTopNav ? 16 : 32,
                vertical: 10,
              ),
              child: Row(
                children: [
                  // Brand Kiri
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () => _selectTab(0),
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'LakonApp',
                            style: TextStyle(
                              fontFamily: 'Lora',
                              fontFamilyFallback: kLoraFallback,
                              fontSize: isCompactTopNav ? 16.5 : 19,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFF3ECE0),
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Navigasi Utama Tengah (3 tab: Beranda, Permainan, Peringkat;
                  // Profil tampil 1x di pojok kanan bersama avatar & progres)
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(3, (i) {
                            final isSelected = activeIndex == i;
                            final GlobalKey? navItemKey =
                                i == 1 ? _permainanNavKey : null;
                            final label = _webNavLabels[i];
                            return Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: isCompactTopNav ? 4 : 7,
                              ),
                              child: MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  key: navItemKey,
                                  onTap: () => _selectTab(i),
                                  behavior: HitTestBehavior.opaque,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    curve: Curves.easeOutCubic,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isCompactTopNav ? 10 : 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(0xFF3A3229)
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _buildNavTabIcon(
                                          i,
                                          size: isCompactTopNav ? 16 : 17,
                                          color: isSelected
                                              ? const Color(0xFFE8C868)
                                              : const Color(0xFFB9AD9A),
                                        ),
                                        SizedBox(
                                          width: isCompactTopNav ? 5 : 7,
                                        ),
                                        Text(
                                          label,
                                          style: TextStyle(
                                            fontFamily: 'Inter',
                                            fontFamilyFallback: kInterFallback,
                                            fontSize:
                                                isCompactTopNav ? 12.2 : 13,
                                            fontWeight: isSelected
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            color: isSelected
                                                ? const Color(0xFFF5EFE4)
                                                : const Color(0xFFC5B9A6),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Kanan: Tombol Panduan (?) + Satu-satunya Tombol Profil
                  ListenableBuilder(
                    listenable: _progress,
                    builder: (context, _) {
                      final isProfileSelected = activeIndex == 3;
                      final rawName = _progress.userName.trim();
                      final firstName = rawName.isEmpty
                          ? 'Profil'
                          : rawName.split(RegExp(r'\s+')).first;
                      final shortLabel = firstName.length > 11
                          ? '${firstName.substring(0, 10)}…'
                          : firstName;
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Tooltip(
                            message: 'Panduan Fitur',
                            child: MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: _PressableScale(
                                onTap: () {
                                  if (activeIndex != 0) _selectTab(0);
                                  Future<void>.delayed(
                                    const Duration(milliseconds: 120),
                                    () {
                                      if (mounted) _startHomeTourManual();
                                    },
                                  );
                                },
                                child: Container(
                                  width: 34,
                                  height: 34,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF342C24),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.help_outline_rounded,
                                    size: 17,
                                    color: Color(0xFFE5D5B5),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: _PressableScale(
                              onTap: () => _selectTab(3),
                              child: AnimatedContainer(
                                key: const ValueKey('web_single_profile_btn'),
                                duration: const Duration(milliseconds: 220),
                                padding: const EdgeInsets.fromLTRB(10, 5, 6, 5),
                                decoration: BoxDecoration(
                                  color: isProfileSelected
                                      ? const Color(0xFF473D32)
                                      : const Color(0xFF342C24),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          isCompactTopNav ? 'Profil' : shortLabel,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontFamily: 'Inter',
                                            fontFamilyFallback: kInterFallback,
                                            fontSize: 11.5,
                                            fontWeight: isProfileSelected
                                                ? FontWeight.w700
                                                : FontWeight.w600,
                                            color: isProfileSelected
                                                ? const Color(0xFFE8C868)
                                                : const Color(0xFFF3ECE0),
                                          ),
                                        ),
                                        Text(
                                          '${_progress.completedCount}/${LearningProgressService.totalTargets} Candi',
                                          style: const TextStyle(
                                            fontFamily: 'Inter',
                                            fontFamilyFallback: kInterFallback,
                                            fontSize: 9.5,
                                            color: Color(0xFFBBA98C),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(width: 8),
                                    LakonAvatar(
                                      avatarUrl: _progress.avatarUrl,
                                      initials: _progress.initials,
                                      size: 28,
                                      backgroundColor: isProfileSelected
                                          ? const Color(0xFFE8C868)
                                          : const Color(0xFFD5B87A),
                                      textColor: const Color(0xFF26201A),
                                      fontSize: 10.5,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Header Top Bar khusus HP Web (< 760px) dengan tombol Hamburger.
  Widget _buildWebMobileHamburgerBar(int activeIndex) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF25201B),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 54,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => _selectTab(0),
                    behavior: HitTestBehavior.opaque,
                    child: const Text(
                      'LakonApp',
                      style: TextStyle(
                        fontFamily: 'Lora',
                        fontFamilyFallback: kLoraFallback,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFF3ECE0),
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                if (activeIndex == 0) ...[
                  Tooltip(
                    message: 'Panduan Fitur',
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: _PressableScale(
                        onTap: _startHomeTourManual,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFF342C24),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.help_outline_rounded,
                            size: 18,
                            color: Color(0xFFE5D5B5),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Material(
                    color: const Color(0xFF342C24),
                    borderRadius: BorderRadius.circular(6),
                    child: InkWell(
                      key: const ValueKey('web_hamburger_btn'),
                      borderRadius: BorderRadius.circular(6),
                      onTap: () => _scaffoldKey.currentState?.openEndDrawer(),
                      child: const SizedBox(
                        width: 40,
                        height: 38,
                        child: Icon(
                          Icons.menu_rounded,
                          size: 22,
                          color: Color(0xFFF3ECE0),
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
    );
  }

  /// Drawer Navigasi untuk HP Web (< 760px): berisi 1 Profil, 4 menu tab, dan pintasan fitur.
  Widget _buildWebHamburgerDrawer(int activeIndex) {
    return Drawer(
      width: 288,
      backgroundColor: const Color(0xFF25201B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
      ),
      child: SafeArea(
        child: ListenableBuilder(
          listenable: _progress,
          builder: (context, _) {
            final userName = _progress.userName.trim().isEmpty
                ? 'Penjelajah'
                : _progress.userName.trim();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 12, 10),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'LakonApp',
                          style: TextStyle(
                            fontFamily: 'Lora',
                            fontFamilyFallback: kLoraFallback,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFF3ECE0),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFFD5C7B2),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Material(
                    color: activeIndex == 3
                        ? const Color(0xFF42382E)
                        : const Color(0xFF312A23),
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        Navigator.of(context).pop();
                        _selectTab(3);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            LakonAvatar(
                              avatarUrl: _progress.avatarUrl,
                              initials: _progress.initials,
                              size: 40,
                              backgroundColor: const Color(0xFFE8C868),
                              textColor: const Color(0xFF231E18),
                              fontSize: 14,
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    userName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontFamilyFallback: kInterFallback,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFF3ECE0),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Paspor · ${_progress.completedCount}/${LearningProgressService.totalTargets} Candi',
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontFamilyFallback: kInterFallback,
                                      fontSize: 11,
                                      color: Color(0xFFD5B87A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: Color(0xFFCBBBA2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      _buildDrawerNavTile(
                        icon: Icons.home_outlined,
                        label: 'Beranda',
                        selected: activeIndex == 0,
                        onTap: () {
                          Navigator.of(context).pop();
                          _selectTab(0);
                        },
                      ),
                      _buildDrawerNavTile(
                        icon: Icons.sports_esports_outlined,
                        label: 'Permainan',
                        selected: activeIndex == 1,
                        onTap: () {
                          Navigator.of(context).pop();
                          _selectTab(1);
                        },
                      ),
                      _buildDrawerNavTile(
                        icon: Icons.leaderboard_outlined,
                        label: 'Peringkat',
                        selected: activeIndex == 2,
                        onTap: () {
                          Navigator.of(context).pop();
                          _selectTab(2);
                        },
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                        child: Divider(height: 1, color: Color(0xFF3A3229)),
                      ),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(10, 0, 10, 6),
                        child: Text(
                          'EKSPLORASI CANDI',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kInterFallback,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.9,
                            color: Color(0xFF9E9281),
                          ),
                        ),
                      ),
                      _buildDrawerNavTile(
                        icon: Icons.auto_stories_outlined,
                        label: 'Budaya Nusantara',
                        onTap: () {
                          Navigator.of(context).pop();
                          _openMonographPicker(MonographType.budaya);
                        },
                      ),
                      _buildDrawerNavTile(
                        icon: Icons.history_edu_outlined,
                        label: 'Sejarah Candi',
                        onTap: () {
                          Navigator.of(context).pop();
                          _openMonographPicker(MonographType.sejarah);
                        },
                      ),
                      _buildDrawerNavTile(
                        icon: Icons.view_in_ar_outlined,
                        label: 'Jelajah Model 3D',
                        onTap: () {
                          Navigator.of(context).pop();
                          _openJelajahScreen();
                        },
                      ),
                      _buildDrawerNavTile(
                        icon: Icons.quiz_outlined,
                        label: 'Kuis Candi',
                        onTap: () {
                          Navigator.of(context).pop();
                          _openKuisScreen();
                        },
                      ),
                      _buildDrawerNavTile(
                        icon: Icons.auto_awesome_outlined,
                        label: 'Tanya AI (Laras)',
                        onTap: () {
                          Navigator.of(context).pop();
                          _openAiScreen();
                        },
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
                  child: Material(
                    color: const Color(0xFF342C24),
                    borderRadius: BorderRadius.circular(6),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () {
                        Navigator.of(context).pop();
                        if (_selectedIndex != 0) _selectTab(0);
                        Future<void>.delayed(
                          const Duration(milliseconds: 160),
                          () {
                            if (mounted) _startHomeTourManual();
                          },
                        );
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.help_outline_rounded,
                              size: 17,
                              color: Color(0xFFE8C868),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Panduan Fitur',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: kInterFallback,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFF3ECE0),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildDrawerNavTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool selected = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? const Color(0xFF3A3229) : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 19,
                  color: selected
                      ? const Color(0xFFE8C868)
                      : const Color(0xFFB9AD9A),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kInterFallback,
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? const Color(0xFFF5EFE4)
                          : const Color(0xFFD9CFBE),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final safeIndex = _selectedIndex.clamp(0, _navTabCount - 1);
    final screenW = MediaQuery.sizeOf(context).width;
    final useTopNav = screenW >= 760;
    final useWebHamburger = _isWebUi && !useTopNav;
    final pages = [
      _buildHomePage(useTopNav: useTopNav),
      PermainanHubScreen(
        onPlayingStateChanged: (isPlaying) {
          if (_hasActivePuzzleProgress != isPlaying && mounted) {
            setState(() => _hasActivePuzzleProgress = isPlaying);
          }
        },
      ),
      const PeringkatScreen(),
      ProfileScreen(
        onOpenJelajah: _openJelajahScreen,
        onOpenQuiz: _openKuisScreen,
      ),
    ];

    final shouldGuardPuzzleBack = safeIndex == 1 && _hasActivePuzzleProgress;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (_showWelcomeOnboarding) {
            _dismissWelcomeOnboarding();
            return;
          }
          if (_showHomeTour) {
            _completeHomeTour();
          }
        },
      },
      child: Focus(
        autofocus: kIsWeb,
        child: PopScope(
      canPop: !shouldGuardPuzzleBack && !_showHomeTour && !_showWelcomeOnboarding,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _showWelcomeOnboarding) {
          _dismissWelcomeOnboarding();
          return;
        }
        if (!didPop && _showHomeTour) {
          _completeHomeTour();
          return;
        }
        if (!didPop && shouldGuardPuzzleBack) {
          _selectTab(0);
        }
      },
      child: Stack(
        children: [
          Scaffold(
            key: _scaffoldKey,
            backgroundColor: const Color(0xFF2B2621),
            endDrawer: (useWebHamburger && !shouldGuardPuzzleBack)
                ? _buildWebHamburgerDrawer(safeIndex)
                : null,
            body: Column(
              children: [
                if (useTopNav && !shouldGuardPuzzleBack)
                  _buildWebTopNav(safeIndex)
                else if (useWebHamburger && !shouldGuardPuzzleBack)
                  _buildWebMobileHamburgerBar(safeIndex),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    reverseDuration: const Duration(milliseconds: 200),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      final isIncoming = child.key == ValueKey<int>(safeIndex);
                      final offsetX = isIncoming
                          ? _tabSlideDirection * 0.045
                          : -_tabSlideDirection * 0.03;
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: Offset(offsetX, 0.0),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey<int>(safeIndex),
                      child: pages[safeIndex],
                    ),
                  ),
                ),
              ],
            ),
            floatingActionButton: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutBack,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              ),
              child: shouldGuardPuzzleBack
                  ? const SizedBox.shrink(key: ValueKey('fab_hidden'))
                  : KeyedSubtree(
                      key: const ValueKey('fab_visible'),
                      child: _buildFloatingAiButton(),
                    ),
            ),
            floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
            bottomNavigationBar:
                (shouldGuardPuzzleBack || useTopNav || useWebHamburger)
                    ? null
                    : ColoredBox(
                        color: const Color(0xFF2B2621),
                        child: SafeArea(
                          top: false,
                          child: _buildBottomNav(safeIndex),
                        ),
                      ),
          ),
          if (_showWelcomeOnboarding && safeIndex == 0)
            Positioned.fill(
              child: _buildWelcomeOnboardingOverlay(),
            ),
          if (_showHomeTour && safeIndex == 0)
            Positioned.fill(
              child: SpotlightTourOverlay(
                steps: _homeTourSteps,
                onFinish: _completeHomeTour,
                onSkip: _completeHomeTour,
              ),
            ),
        ],
      ),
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
