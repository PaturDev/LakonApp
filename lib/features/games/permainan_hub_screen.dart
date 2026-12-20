import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/learning_progress_service.dart';
import '../home/widgets/christmas_hero_effects.dart';
import '../puzzle/candi_puzzle_screen.dart';
import 'memory_relief_data.dart';
import 'memory_relief_screen.dart';

enum _HubMode {
  lobby,
  puzzle,
  memory,
}

class PermainanHubScreen extends StatefulWidget {
  final ValueChanged<bool>? onPlayingStateChanged;

  const PermainanHubScreen({
    super.key,
    this.onPlayingStateChanged,
  });

  @override
  State<PermainanHubScreen> createState() => _PermainanHubScreenState();
}

class _PermainanHubScreenState extends State<PermainanHubScreen> {
  final _progress = LearningProgressService.instance;

  _HubMode _mode = _HubMode.lobby;
  bool _childRoundActive = false;

  @override
  void initState() {
    super.initState();
    _progress.ensureGameProgressLoaded();
  }

  void _openPuzzle() {
    HapticFeedback.selectionClick();
    setState(() {
      _mode = _HubMode.puzzle;
    });
  }

  void _openMemory() {
    HapticFeedback.selectionClick();
    setState(() {
      _mode = _HubMode.memory;
    });
  }

  void _backToLobby() {
    if (_childRoundActive) return;
    HapticFeedback.selectionClick();
    setState(() {
      _mode = _HubMode.lobby;
    });
    widget.onPlayingStateChanged?.call(false);
  }

  void _handleChildPlayingChanged(bool active) {
    _childRoundActive = active;
    widget.onPlayingStateChanged?.call(active);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _mode == _HubMode.lobby,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _mode != _HubMode.lobby && !_childRoundActive) {
          _backToLobby();
        }
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: _buildCurrentView(),
      ),
    );
  }

  Widget _buildCurrentView() {
    switch (_mode) {
      case _HubMode.puzzle:
        return CandiPuzzleScreen(
          key: const ValueKey('hub_puzzle'),
          isEmbedded: true,
          onBackToHome: _backToLobby,
          onPlayingStateChanged: _handleChildPlayingChanged,
        );
      case _HubMode.memory:
        return MemoryReliefScreen(
          key: const ValueKey('hub_memory'),
          onBackToHub: _backToLobby,
          onPlayingStateChanged: _handleChildPlayingChanged,
        );
      case _HubMode.lobby:
        return _buildLobby();
    }
  }

  Widget _buildLobby() {
    final screenSize = MediaQuery.sizeOf(context);
    final isCompact = screenSize.width < 375;
    final isDesktop = screenSize.width >= 820;
    final hPad = isDesktop ? 32.0 : (isCompact ? 14.0 : 18.0);

    return ColoredBox(
      key: const ValueKey('hub_lobby'),
      color: const Color(0xFF2B2621),
      child: SafeArea(
        top: !kIsWeb,
        bottom: false,
        child: ListenableBuilder(
          listenable: _progress,
          builder: (context, _) {
            final isLoggedIn = _progress.isLoggedIn;
            final totalGamePoints = _progress.totalGamePoints;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: ListView(
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    hPad,
                    isCompact ? 14 : 18,
                    hPad,
                    32,
                  ),
                  children: [
                    // 1. Header Arena Permainan
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFF342D26),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.sports_esports_outlined,
                            size: 20,
                            color: Color(0xFFD5B87A),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Arena Permainan',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Lora',
                              fontFamilyFallback: kLoraFallback,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFF3ECE0),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 2. Total Poin Permainan (paling atas, gabungan 2 game)
                    ChristmasSnowCap(
                      borderRadius: 8,
                      height: 10,
                      variant: 0,
                      child: Container(
                        padding: EdgeInsets.all(isCompact ? 13 : 15),
                        decoration: BoxDecoration(
                          color: const Color(0xFF342D26),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFF28221D),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.stars_rounded,
                                size: 20,
                                color: Color(0xFFE8C868),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Total Poin Permainan',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'Lora',
                                      fontFamilyFallback: kLoraFallback,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFF3ECE0),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    isLoggedIn
                                        ? 'Gabungan poin dari Puzzle & Memory Candi'
                                        : 'Masuk akun untuk menyimpan perolehan poin',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontFamilyFallback: kInterFallback,
                                      fontSize: 11.5,
                                      color: Color(0xFFB5A895),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '$totalGamePoints',
                                  style: const TextStyle(
                                    fontFamily: 'Lora',
                                    fontFamilyFallback: kLoraFallback,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    height: 1.05,
                                    color: Color(0xFFE8C868),
                                  ),
                                ),
                                const Text(
                                  'Poin',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontFamilyFallback: kInterFallback,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFFCBBBA2),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 3. Judul Pilihan Permainan
                    const Text(
                      'Pilih Mini-Game',
                      style: TextStyle(
                        fontFamily: 'Lora',
                        fontFamilyFallback: kLoraFallback,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFF3ECE0),
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (isDesktop)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildGameModeCard(
                              title: 'Puzzle Foto Candi 4×4',
                              badge: '9 Pilihan Candi',
                              meta: '16 Keping · Timer 01:30 · Hingga +50 Poin',
                              description:
                                  'Susun kembali 16 potongan foto asli candi bersejarah Jawa Tengah sebelum waktu habis.',
                              imageAsset: 'assets/images/semua/borobudurB.jpeg',
                              ctaLabel: 'Mainkan Puzzle',
                              icon: Icons.extension_outlined,
                              onTap: _openPuzzle,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: ChristmasSnowCap(
                              borderRadius: 8,
                              height: 10,
                              variant: 1,
                              child: _buildGameModeCard(
                                title: 'Memory Candi Nusantara',
                                badge: '${MemoryDeck.decks.length} Dek Kartu',
                                meta: 'Cocokkan Pasangan · Hingga +40 Poin',
                                description:
                                    'Temukan pasangan foto lanskap dan model 3D candi sambil mengenal fakta arsitekturnya.',
                                imageAsset: 'assets/images/home/prambananbg.jpeg',
                                ctaLabel: 'Mainkan Memory',
                                icon: Icons.style_outlined,
                                onTap: _openMemory,
                              ),
                            ),
                          ),
                        ],
                      )
                    else ...[
                      _buildGameModeCard(
                        title: 'Puzzle Foto Candi 4×4',
                        badge: '9 Pilihan Candi',
                        meta: '16 Keping · Timer 01:30 · Hingga +50 Poin',
                        description:
                            'Susun kembali 16 potongan foto asli candi bersejarah Jawa Tengah sebelum waktu habis.',
                        imageAsset: 'assets/images/semua/borobudurB.jpeg',
                        ctaLabel: 'Mainkan Puzzle',
                        icon: Icons.extension_outlined,
                        onTap: _openPuzzle,
                      ),
                      const SizedBox(height: 12),
                      ChristmasSnowCap(
                        borderRadius: 8,
                        height: 10,
                        variant: 1,
                        child: _buildGameModeCard(
                          title: 'Memory Candi Nusantara',
                          badge: '${MemoryDeck.decks.length} Dek Kartu',
                          meta: 'Cocokkan Pasangan · Hingga +40 Poin',
                          description:
                              'Temukan pasangan foto lanskap dan model 3D candi sambil mengenal fakta arsitekturnya.',
                          imageAsset: 'assets/images/home/prambananbg.jpeg',
                          ctaLabel: 'Mainkan Memory',
                          icon: Icons.style_outlined,
                          onTap: _openMemory,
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

  Widget _buildGameModeCard({
    required String title,
    required String badge,
    required String meta,
    required String description,
    required String imageAsset,
    required String ctaLabel,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF342D26),
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 8,
                child: Image.asset(
                  imageAsset,
                  cacheWidth: kIsWeb ? 720 : null,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        const Color(0xFF231E18).withValues(alpha: 0.78),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF231E18).withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kInterFallback,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFD5B87A),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 17, color: const Color(0xFFD5B87A)),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        title,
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
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  meta,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kInterFallback,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFD5B87A),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kInterFallback,
                    fontSize: 12,
                    height: 1.45,
                    color: Color(0xFFCBBBA2),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: onTap,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFF3ECE0),
                      backgroundColor: const Color(0xFF2B251F),
                      side: BorderSide.none,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: Text(
                      ctaLabel,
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
          ),
        ],
      ),
    );
  }
}
