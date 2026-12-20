import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../models/candi_3d_data.dart';
import '../../../models/candi_monograph_data.dart';
import '../../../services/learning_progress_service.dart';
import '../../../widgets/lakon_asset_icon.dart';

const List<String> _kLoraFallback = ['Georgia', 'serif'];
const List<String> _kInterFallback = ['Roboto', 'sans-serif'];

/// Data titik koordinat relatif (0.0..1.0) setiap candi pada
/// `assets/images/peta_candi_jateng.jpg` (1024 × 618).
class TempleMapPin {
  final String templeId;
  final String shortLabel;
  final String regionLabel;
  final String gpsText;
  final double nx;
  final double ny;

  const TempleMapPin({
    required this.templeId,
    required this.shortLabel,
    required this.regionLabel,
    required this.gpsText,
    required this.nx,
    required this.ny,
  });

  static const double mapAspectRatio = 1024 / 618;

  static const List<TempleMapPin> all = [
    TempleMapPin(
      templeId: 'borobudur',
      shortLabel: 'Borobudur',
      regionLabel: 'Kab. Magelang',
      gpsText: '7.6079° S, 110.2038° E',
      nx: 0.237,
      ny: 0.606,
    ),
    TempleMapPin(
      templeId: 'pawon',
      shortLabel: 'Pawon',
      regionLabel: 'Kab. Magelang',
      gpsText: '7.6062° S, 110.2195° E',
      nx: 0.244,
      ny: 0.602,
    ),
    TempleMapPin(
      templeId: 'mendut',
      shortLabel: 'Mendut',
      regionLabel: 'Kab. Magelang',
      gpsText: '7.6048° S, 110.2300° E',
      nx: 0.251,
      ny: 0.606,
    ),
    TempleMapPin(
      templeId: 'gedong_songo',
      shortLabel: 'Gedong Songo',
      regionLabel: 'Kab. Semarang',
      gpsText: '7.2099° S, 110.3422° E',
      nx: 0.293,
      ny: 0.354,
    ),
    TempleMapPin(
      templeId: 'prambanan',
      shortLabel: 'Prambanan',
      regionLabel: 'Sleman / Klaten',
      gpsText: '7.7520° S, 110.4915° E',
      nx: 0.346,
      ny: 0.696,
    ),
    TempleMapPin(
      templeId: 'sewu',
      shortLabel: 'Sewu',
      regionLabel: 'Kab. Klaten',
      gpsText: '7.7439° S, 110.4929° E',
      nx: 0.349,
      ny: 0.685,
    ),
    TempleMapPin(
      templeId: 'plaosan',
      shortLabel: 'Plaosan',
      regionLabel: 'Kab. Klaten',
      gpsText: '7.7408° S, 110.5047° E',
      nx: 0.355,
      ny: 0.688,
    ),
    TempleMapPin(
      templeId: 'sukuh',
      shortLabel: 'Sukuh',
      regionLabel: 'Kab. Karanganyar',
      gpsText: '7.6273° S, 111.1314° E',
      nx: 0.590,
      ny: 0.616,
    ),
    TempleMapPin(
      templeId: 'cetho',
      shortLabel: 'Cetho',
      regionLabel: 'Kab. Karanganyar',
      gpsText: '7.5955° S, 111.1583° E',
      nx: 0.600,
      ny: 0.594,
    ),
  ];
}

class InteractiveTempleMapDialog extends StatefulWidget {
  final String mapAssetPath;
  final void Function(String templeId, MonographType type) onOpenMonograph;
  final void Function(Candi3DItem item) onOpen3D;

  const InteractiveTempleMapDialog({
    super.key,
    required this.mapAssetPath,
    required this.onOpenMonograph,
    required this.onOpen3D,
  });

  @override
  State<InteractiveTempleMapDialog> createState() =>
      _InteractiveTempleMapDialogState();
}

class _InteractiveTempleMapDialogState extends State<InteractiveTempleMapDialog>
    with TickerProviderStateMixin {
  final TransformationController _transformController =
      TransformationController();
  final ScrollController _chipScrollController = ScrollController();
  final LearningProgressService _progress = LearningProgressService.instance;

  late final AnimationController _cameraAnimController;
  late final AnimationController _pulseController;
  Animation<Matrix4>? _cameraAnimation;

  String? _selectedTempleId;
  Size _viewportSize = Size.zero;
  Size _mapRenderSize = Size.zero;
  Offset _mapOriginInViewport = Offset.zero;
  bool _canScrollChipsLeft = false;
  bool _canScrollChipsRight = true;
  bool _userScrolledChips = false;

  static const double _minScale = 1.0;
  static const double _maxScale = 5.5;

  @override
  void initState() {
    super.initState();
    _cameraAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..addListener(() {
        final anim = _cameraAnimation;
        if (anim != null) {
          _transformController.value = anim.value;
        }
      });

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _chipScrollController.addListener(_updateChipScrollEdges);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateChipScrollEdges();
      _runGentleChipScrollHint();
    });
  }

  void _updateChipScrollEdges() {
    if (!mounted || !_chipScrollController.hasClients) return;
    final pos = _chipScrollController.position;
    final canLeft = pos.pixels > 6;
    final canRight = pos.maxScrollExtent > 6 && pos.pixels < pos.maxScrollExtent - 6;
    if (canLeft != _canScrollChipsLeft || canRight != _canScrollChipsRight) {
      setState(() {
        _canScrollChipsLeft = canLeft;
        _canScrollChipsRight = canRight;
      });
    }
  }

  Future<void> _runGentleChipScrollHint() async {
    await Future<void>.delayed(const Duration(milliseconds: 480));
    if (!mounted || _userScrolledChips || !_chipScrollController.hasClients) {
      return;
    }
    final maxExtent = _chipScrollController.position.maxScrollExtent;
    if (maxExtent <= 20) return;

    final peekOffset = maxExtent < 44 ? maxExtent : 44.0;
    await _chipScrollController.animateTo(
      peekOffset,
      duration: const Duration(milliseconds: 460),
      curve: Curves.easeOutCubic,
    );
    if (!mounted || _userScrolledChips || !_chipScrollController.hasClients) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 140));
    if (!mounted || _userScrolledChips || !_chipScrollController.hasClients) {
      return;
    }
    await _chipScrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 540),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _chipScrollController.removeListener(_updateChipScrollEdges);
    _chipScrollController.dispose();
    _cameraAnimController.dispose();
    _pulseController.dispose();
    _transformController.dispose();
    super.dispose();
  }

  void _animateCameraTo(Matrix4 target) {
    _cameraAnimController.stop();
    _cameraAnimation = Matrix4Tween(
      begin: _transformController.value.clone(),
      end: target,
    ).animate(
      CurvedAnimation(
        parent: _cameraAnimController,
        curve: Curves.easeOutCubic,
      ),
    );
    _cameraAnimController
      ..reset()
      ..forward();
  }

  void _resetCamera({bool clearSelection = false}) {
    HapticFeedback.selectionClick();
    if (clearSelection && _selectedTempleId != null) {
      setState(() => _selectedTempleId = null);
    }
    _animateCameraTo(Matrix4.identity());
  }

  void _zoomBy(double factor) {
    if (_viewportSize == Size.zero) return;
    HapticFeedback.selectionClick();
    final current = _transformController.value;
    final currentScale = current.getMaxScaleOnAxis();
    final nextScale = (currentScale * factor).clamp(_minScale, _maxScale);
    if ((nextScale - currentScale).abs() < 0.01) return;

    final center = Offset(_viewportSize.width / 2, _viewportSize.height / 2);
    final scenePoint = _transformController.toScene(center);
    final tx = center.dx - scenePoint.dx * nextScale;
    final ty = center.dy - scenePoint.dy * nextScale;

    final clamped = _clampTranslation(tx, ty, nextScale);
    final target = Matrix4.identity()
      ..translateByDouble(clamped.dx, clamped.dy, 0.0, 1.0)
      ..scaleByDouble(nextScale, nextScale, 1.0, 1.0);
    _animateCameraTo(target);
  }

  void _focusPin(TempleMapPin pin) {
    HapticFeedback.selectionClick();
    setState(() => _selectedTempleId = pin.templeId);

    if (_viewportSize == Size.zero || _mapRenderSize == Size.zero) return;

    const double targetScale = 2.85;
    final pinInScene = Offset(
      _mapOriginInViewport.dx + pin.nx * _mapRenderSize.width,
      _mapOriginInViewport.dy + pin.ny * _mapRenderSize.height,
    );

    final tx = (_viewportSize.width / 2) - pinInScene.dx * targetScale;
    final ty = (_viewportSize.height * 0.48) - pinInScene.dy * targetScale;
    final clamped = _clampTranslation(tx, ty, targetScale);

    final target = Matrix4.identity()
      ..translateByDouble(clamped.dx, clamped.dy, 0.0, 1.0)
      ..scaleByDouble(targetScale, targetScale, 1.0, 1.0);
    _animateCameraTo(target);
  }

  Offset _clampTranslation(double tx, double ty, double scale) {
    final scaledW = _viewportSize.width * scale;
    final scaledH = _viewportSize.height * scale;
    final minX = (_viewportSize.width - scaledW).clamp(-scaledW, 0.0);
    final minY = (_viewportSize.height - scaledH).clamp(-scaledH, 0.0);
    return Offset(
      tx.clamp(minX, 0.0),
      ty.clamp(minY, 0.0),
    );
  }

  CandiMonograph? _monographById(String id) {
    for (final item in CandiMonograph.list) {
      if (item.id == id) return item;
    }
    return null;
  }

  Candi3DItem? _candi3DById(String id) {
    for (final item in Candi3DItem.list) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final selectedPin = _selectedTempleId == null
        ? null
        : TempleMapPin.all.firstWhere(
            (p) => p.templeId == _selectedTempleId,
            orElse: () => TempleMapPin.all.first,
          );
    final selectedMonograph =
        selectedPin != null ? _monographById(selectedPin.templeId) : null;

    final screenW = MediaQuery.sizeOf(context).width;
    final isDesktop = screenW >= 960;

    final Widget detailSwitcher = AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.08),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: (selectedPin != null && selectedMonograph != null)
          ? _buildSelectedTempleCard(
              pin: selectedPin,
              monograph: selectedMonograph,
            )
          : _buildEmptyHintCard(),
    );

    return Dialog.fullscreen(
      backgroundColor: const Color(0xFF1A1612),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1680),
            child: Column(
              children: [
            // 1. Header Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 12, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Peta 9 Candi',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Lora',
                            fontFamilyFallback: _kLoraFallback,
                            fontSize: 17.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFF6EFE3),
                          ),
                        ),
                        SizedBox(height: 1),
                        Text(
                          'Ketuk pin atau pilih candi untuk Zoom',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: _kInterFallback,
                            fontSize: 11,
                            color: Color(0xFFC9BCA8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Tutup peta',
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Color(0xFFE8C868),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Interactive Map Area (Side-by-Side di PC >= 960px, Vertikal di HP/Tablet)
            Expanded(
              child: isDesktop
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(24, 4, 24, 18),
                      child: Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFF12100D),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: _buildMapCanvas(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          SizedBox(
                            width: 390,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF241E18),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'PILIH LOKASI 9 CANDI',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontFamilyFallback: _kInterFallback,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.8,
                                          color: Color(0xFFE8C868),
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      ListenableBuilder(
                                        listenable: _progress,
                                        builder: (context, _) {
                                          return Wrap(
                                            spacing: 8,
                                            runSpacing: 8,
                                            children: TempleMapPin.all
                                                .map((pin) {
                                              final isSelected = pin.templeId ==
                                                  _selectedTempleId;
                                              final isDone = _progress
                                                  .isTempleCompleted(
                                                pin.templeId,
                                              );
                                              return MouseRegion(
                                                cursor:
                                                    SystemMouseCursors.click,
                                                child: GestureDetector(
                                                  onTap: () => _focusPin(pin),
                                                  child: AnimatedContainer(
                                                    duration: const Duration(
                                                      milliseconds: 220,
                                                    ),
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 12,
                                                      vertical: 7,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: isSelected
                                                          ? const Color(
                                                              0xFFE8C868)
                                                          : const Color(
                                                              0xFF332B22),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        6,
                                                      ),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        if (isDone) ...[
                                                          Icon(
                                                            Icons
                                                                .check_circle_rounded,
                                                            size: 13,
                                                            color: isSelected
                                                                ? const Color(
                                                                    0xFF231D16)
                                                                : const Color(
                                                                    0xFFE8C868),
                                                          ),
                                                          const SizedBox(
                                                            width: 5,
                                                          ),
                                                        ],
                                                        Text(
                                                          pin.shortLabel,
                                                          style: TextStyle(
                                                            fontFamily: 'Inter',
                                                            fontFamilyFallback:
                                                                _kInterFallback,
                                                            fontSize: 11.5,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: isSelected
                                                                ? const Color(
                                                                    0xFF231D16)
                                                                : const Color(
                                                                    0xFFF3ECE0),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              );
                                            }).toList(),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),
                                detailSwitcher,
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFF12100D),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: _buildMapCanvas(),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildHorizontalChipStrip(),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 640),
                              child: detailSwitcher,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMapCanvas() {
    return LayoutBuilder(
                      builder: (context, constraints) {
                        _viewportSize = constraints.biggest;
                        final vw = constraints.maxWidth;
                        final vh = constraints.maxHeight;
                        const aspect = TempleMapPin.mapAspectRatio;
                        double mw = vw;
                        double mh = mw / aspect;
                        if (mh > vh) {
                          mh = vh;
                          mw = mh * aspect;
                        }
                        _mapRenderSize = Size(mw, mh);
                        _mapOriginInViewport = Offset(
                          (vw - mw) / 2,
                          (vh - mh) / 2,
                        );

                        return Stack(
                          children: [
                            InteractiveViewer(
                              transformationController: _transformController,
                              minScale: _minScale,
                              maxScale: _maxScale,
                              boundaryMargin: const EdgeInsets.all(24),
                              child: SizedBox(
                                width: vw,
                                height: vh,
                                child: Center(
                                  child: SizedBox(
                                    width: mw,
                                    height: mh,
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Positioned.fill(
                                          child: Image.asset(
                                            widget.mapAssetPath,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        // Subtle warm tint so gold pins pop cleanly
                                        Positioned.fill(
                                          child: IgnorePointer(
                                            child: Container(
                                              color: const Color(0xFF1A140D)
                                                  .withValues(alpha: 0.14),
                                            ),
                                          ),
                                        ),
                                        // 9 Interactive Pins
                                        ListenableBuilder(
                                          listenable: _progress,
                                          builder: (context, _) {
                                            return Stack(
                                              clipBehavior: Clip.none,
                                              children: TempleMapPin.all
                                                  .map((pin) {
                                                final isSelected =
                                                    pin.templeId ==
                                                        _selectedTempleId;
                                                final isCompleted = _progress
                                                    .isTempleCompleted(
                                                  pin.templeId,
                                                );
                                                return _buildMapPin(
                                                  pin: pin,
                                                  mapWidth: mw,
                                                  mapHeight: mh,
                                                  isSelected: isSelected,
                                                  isCompleted: isCompleted,
                                                );
                                              }).toList(),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // Zoom & Reset Floating Controls (Top-Right)
                            Positioned(
                              top: 12,
                              right: 12,
                              child: Column(
                                children: [
                                  _MapControlButton(
                                    icon: Icons.add_rounded,
                                    tooltip: 'Perbesar',
                                    onTap: () => _zoomBy(1.45),
                                  ),
                                  const SizedBox(height: 8),
                                  _MapControlButton(
                                    icon: Icons.remove_rounded,
                                    tooltip: 'Perkecil',
                                    onTap: () => _zoomBy(1 / 1.45),
                                  ),
                                  const SizedBox(height: 8),
                                  _MapControlButton(
                                    icon: Icons.center_focus_strong_rounded,
                                    tooltip: 'Reset tampilan peta',
                                    onTap: () =>
                                        _resetCamera(clearSelection: true),
                                  ),
                                ],
                              ),
                            ),

                            // Legend Badge (Top-Left)
                            Positioned(
                              top: 12,
                              left: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1C1712)
                                      .withValues(alpha: 0.86),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.touch_app_rounded,
                                      size: 13,
                                      color: Color(0xFFE8C868),
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'Jawa Tengah · 9 Candi',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontFamilyFallback: _kInterFallback,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFFF3ECE0),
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

  Widget _buildHorizontalChipStrip() {
    return SizedBox(
              height: 38,
              child: Stack(
                children: [
                  NotificationListener<UserScrollNotification>(
                    onNotification: (_) {
                      _userScrolledChips = true;
                      return false;
                    },
                    child: ListenableBuilder(
                      listenable: _progress,
                      builder: (context, _) {
                        return ListView.separated(
                          controller: _chipScrollController,
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          itemCount: TempleMapPin.all.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final pin = TempleMapPin.all[index];
                            final isSelected =
                                pin.templeId == _selectedTempleId;
                            final isDone =
                                _progress.isTempleCompleted(pin.templeId);
                            return GestureDetector(
                              onTap: () {
                                _userScrolledChips = true;
                                _focusPin(pin);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFFE8C868)
                                      : const Color(0xFF2D261F),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (isDone) ...[
                                      Icon(
                                        Icons.check_circle_rounded,
                                        size: 13,
                                        color: isSelected
                                            ? const Color(0xFF231D16)
                                            : const Color(0xFFE8C868),
                                      ),
                                      const SizedBox(width: 5),
                                    ],
                                    Text(
                                      pin.shortLabel,
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontFamilyFallback: _kInterFallback,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: isSelected
                                            ? const Color(0xFF231D16)
                                            : const Color(0xFFF3ECE0),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  // Subtle left fade + chevron when scrolled right
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 220),
                        opacity: _canScrollChipsLeft ? 1.0 : 0.0,
                        child: Container(
                          width: 34,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                const Color(0xFF1A1612),
                                const Color(0xFF1A1612).withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 4),
                          child: Icon(
                            Icons.chevron_left_rounded,
                            size: 16,
                            color: const Color(0xFFE8C868)
                                .withValues(alpha: 0.72),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Subtle right fade + chevron hinting more candis
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 220),
                        opacity: _canScrollChipsRight ? 1.0 : 0.0,
                        child: Container(
                          width: 38,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerRight,
                              end: Alignment.centerLeft,
                              colors: [
                                const Color(0xFF1A1612),
                                const Color(0xFF1A1612).withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 4),
                          child: Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: const Color(0xFFE8C868)
                                .withValues(alpha: 0.78),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
  }

  Widget _buildMapPin({
    required TempleMapPin pin,
    required double mapWidth,
    required double mapHeight,
    required bool isSelected,
    required bool isCompleted,
  }) {
    final double px = pin.nx * mapWidth;
    final double py = pin.ny * mapHeight;
    final double tapSize = isSelected ? 36 : 28;

    return Positioned(
      left: px - tapSize / 2,
      top: py - tapSize / 2,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => _focusPin(pin),
        child: SizedBox(
          width: tapSize,
          height: tapSize,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              if (isSelected)
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, _) {
                    final pulse = _pulseController.value;
                    final ringSize = 24.0 + pulse * 14.0;
                    return Container(
                      width: ringSize,
                      height: ringSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFE8C868)
                            .withValues(alpha: 0.28 * (1.0 - pulse * 0.6)),
                        border: Border.all(
                          color: const Color(0xFFE8C868)
                              .withValues(alpha: 0.85 - pulse * 0.45),
                          width: 1.4,
                        ),
                      ),
                    );
                  },
                ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: isSelected ? 16 : 12,
                height: isSelected ? 16 : 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? const Color(0xFFE8C868)
                      : (isCompleted
                          ? const Color(0xFFD5B87A)
                          : const Color(0xFFF6EFE3)),
                  border: Border.all(
                    color: const Color(0xFF1F1913),
                    width: isSelected ? 2.2 : 1.6,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.55),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Positioned(
                  bottom: tapSize - 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1813).withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      pin.shortLabel,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: _kInterFallback,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFFFF2C6),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyHintCard() {
    return Container(
      key: const ValueKey('map_hint_empty'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF2D261F),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.explore_outlined,
            size: 18,
            color: Color(0xFFE8C868),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Ketuk salah satu pin di peta atau pilih nama candi di atas untuk fokus ke lokasi.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: _kInterFallback,
                fontSize: 11.8,
                height: 1.4,
                color: Color(0xFFE4D8C5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedTempleCard({
    required TempleMapPin pin,
    required CandiMonograph monograph,
  }) {
    final candi3D = _candi3DById(pin.templeId);

    return Container(
      key: ValueKey('map_detail_${pin.templeId}'),
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFF3EBDD),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  width: 62,
                  height: 62,
                  child: Image.asset(
                    monograph.imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: const Color(0xFF3A3128),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.image_outlined,
                        color: Color(0xFFE8C868),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      monograph.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Lora',
                        fontFamilyFallback: _kLoraFallback,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF231D16),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${pin.regionLabel} · ${monograph.yearRange}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: _kInterFallback,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5C4E3D),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 12,
                          color: Color(0xFF8C6B32),
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            pin.gpsText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: _kInterFallback,
                              fontSize: 10.5,
                              color: Color(0xFF6E5E4B),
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
          const SizedBox(height: 11),
          Row(
            children: [
              if (candi3D != null) ...[
                Expanded(
                  flex: 5,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onOpen3D(candi3D);
                    },
                    icon: const LakonAssetIcon(
                      LakonAssetIcon.threeD,
                      size: 14,
                      color: Color(0xFF2B241D),
                    ),
                    label: const Text(
                      'Jelajah 3D',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF2B241D),
                      backgroundColor: const Color(0xFFE6DCC8),
                      side: BorderSide.none,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 10,
                      ),
                      textStyle: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: _kInterFallback,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                flex: 4,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onOpenMonograph(
                      pin.templeId,
                      MonographType.sejarah,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2B241D),
                    backgroundColor: const Color(0xFFE6DCC8),
                    side: BorderSide.none,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 10,
                    ),
                    textStyle: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: _kInterFallback,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'Sejarah',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 4,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onOpenMonograph(
                      pin.templeId,
                      MonographType.budaya,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2B241D),
                    backgroundColor: const Color(0xFFE6DCC8),
                    side: BorderSide.none,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 10,
                    ),
                    textStyle: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: _kInterFallback,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'Budaya',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

class _MapControlButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _MapControlButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: const Color(0xFF1C1712).withValues(alpha: 0.88),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(
              icon,
              size: 18,
              color: const Color(0xFFE8C868),
            ),
          ),
        ),
      ),
    );
  }
}
