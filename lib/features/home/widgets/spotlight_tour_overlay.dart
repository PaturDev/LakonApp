import 'dart:math' as math;

import 'package:flutter/material.dart';

const List<String> _kLoraFallback = ['Georgia', 'serif'];
const List<String> _kInterFallback = ['Roboto', 'sans-serif'];

enum SpotlightShape { circle, roundedRect }

class SpotlightTourStep {
  final GlobalKey targetKey;
  final String badge;
  final String title;
  final String description;
  final IconData? icon;
  final SpotlightShape shape;
  final double padding;
  final bool scrollIntoView;

  const SpotlightTourStep({
    required this.targetKey,
    required this.badge,
    required this.title,
    required this.description,
    this.icon,
    this.shape = SpotlightShape.roundedRect,
    this.padding = 8,
    this.scrollIntoView = true,
  });
}

class SpotlightTourOverlay extends StatefulWidget {
  final List<SpotlightTourStep> steps;
  final VoidCallback onFinish;
  final VoidCallback onSkip;

  const SpotlightTourOverlay({
    super.key,
    required this.steps,
    required this.onFinish,
    required this.onSkip,
  });

  @override
  State<SpotlightTourOverlay> createState() => _SpotlightTourOverlayState();
}

class _SpotlightTourOverlayState extends State<SpotlightTourOverlay>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _pulseController;
  int _currentIndex = 0;
  Rect? _targetRect;
  Rect? _previousRect;
  Size? _lastScreenSize;
  bool _isMeasuring = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _measureStep(_currentIndex);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final size = MediaQuery.sizeOf(context);
    if (_lastScreenSize != null && _lastScreenSize != size) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_isMeasuring) {
          _measureStep(_currentIndex, skipScroll: true);
        }
      });
    }
    _lastScreenSize = size;
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_isMeasuring) {
        _measureStep(_currentIndex, skipScroll: true);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _goToStep(int index) async {
    if (index < 0 || index >= widget.steps.length) return;
    setState(() {
      _currentIndex = index;
    });
    await _measureStep(index);
  }

  Future<void> _measureStep(int index, {bool skipScroll = false}) async {
    if (!mounted || widget.steps.isEmpty) return;
    _isMeasuring = true;
    try {
      final step = widget.steps[index];
      final targetCtx = step.targetKey.currentContext;

      if (!skipScroll && step.scrollIntoView && targetCtx != null) {
        await Scrollable.ensureVisible(
          targetCtx,
          duration: const Duration(milliseconds: 360),
          curve: Curves.easeOutCubic,
          alignment: 0.32,
        );
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted || index != _currentIndex) return;
      }

      final updatedCtx = step.targetKey.currentContext;
      final targetRender = updatedCtx?.findRenderObject();
      final overlayRender = context.findRenderObject();

      if (targetRender is! RenderBox ||
          !targetRender.hasSize ||
          overlayRender is! RenderBox ||
          !overlayRender.hasSize) {
        return;
      }

      final topLeft = overlayRender.globalToLocal(
        targetRender.localToGlobal(Offset.zero),
      );
      final rawRect = (topLeft & targetRender.size).inflate(step.padding);

      final Rect computedRect;
      if (step.shape == SpotlightShape.circle) {
        final radius =
            (math.max(rawRect.width, rawRect.height) / 2).clamp(28.0, 62.0);
        computedRect = Rect.fromCircle(center: rawRect.center, radius: radius);
      } else {
        computedRect = rawRect;
      }

      if (!mounted || index != _currentIndex) return;
      setState(() {
        _previousRect = _targetRect ?? computedRect;
        _targetRect = computedRect;
      });
    } finally {
      _isMeasuring = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.steps.isEmpty) return const SizedBox.shrink();

    final step = widget.steps[_currentIndex];
    final screenSize = MediaQuery.sizeOf(context);
    final safePadding = MediaQuery.paddingOf(context);
    final fallbackRect = Rect.fromCenter(
      center: Offset(screenSize.width / 2, screenSize.height * 0.36),
      width: 120,
      height: 120,
    );
    final activeRect = _targetRect ?? fallbackRect;

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Dark scrim with animated circular / rounded spotlight cutout
          TweenAnimationBuilder<Rect?>(
            key: ValueKey('cutout-$_currentIndex-${activeRect.hashCode}'),
            tween: RectTween(
              begin: _previousRect ?? activeRect,
              end: activeRect,
            ),
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            builder: (context, animatedRect, _) {
              final cutout = animatedRect ?? activeRect;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, _) {
                    return CustomPaint(
                      size: screenSize,
                      painter: _SpotlightPainter(
                        cutoutRect: cutout,
                        shape: step.shape,
                        pulseValue: _pulseController.value,
                      ),
                    );
                  },
                ),
              );
            },
          ),

          // Smart-positioned editorial explanation card
          _buildPositionedCard(
            context: context,
            step: step,
            cutout: activeRect,
            screenSize: screenSize,
            safePadding: safePadding,
          ),
        ],
      ),
    );
  }

  Widget _buildPositionedCard({
    required BuildContext context,
    required SpotlightTourStep step,
    required Rect cutout,
    required Size screenSize,
    required EdgeInsets safePadding,
  }) {
    final topSafe = safePadding.top + 12;
    final bottomSafe = safePadding.bottom + 12;
    const double estimatedCardHeight = 206;
    const double cardMaxWidth = 360;
    const double gap = 14;

    final spaceRight = screenSize.width - cutout.right - 16 - gap;
    final spaceLeft = cutout.left - 16 - gap;
    final bool canPlaceSide = screenSize.width >= 820 &&
        (spaceRight >= cardMaxWidth || spaceLeft >= cardMaxWidth);

    double? leftPos;
    double? rightPos;
    double? topPos;
    double? bottomPos;

    if (canPlaceSide) {
      if (spaceRight >= spaceLeft) {
        leftPos = (cutout.right + gap)
            .clamp(16.0, screenSize.width - cardMaxWidth - 16);
      } else {
        leftPos = (cutout.left - gap - cardMaxWidth)
            .clamp(16.0, screenSize.width - cardMaxWidth - 16);
      }
      final maxTop = math.max(
        topSafe,
        screenSize.height - bottomSafe - estimatedCardHeight,
      );
      topPos = (cutout.center.dy - estimatedCardHeight / 2)
          .clamp(topSafe, maxTop);
    } else {
      leftPos = 16;
      rightPos = 16;
      final spaceAbove = cutout.top - topSafe - gap;
      final spaceBelow = screenSize.height - bottomSafe - cutout.bottom - gap;
      final bool placeBelow =
          spaceBelow >= estimatedCardHeight || spaceBelow >= spaceAbove;

      if (placeBelow) {
        final maxTop = math.max(
          topSafe,
          screenSize.height - bottomSafe - estimatedCardHeight,
        );
        topPos = (cutout.bottom + gap).clamp(topSafe, maxTop);
      } else {
        final maxBottom = math.max(
          bottomSafe,
          screenSize.height - topSafe - estimatedCardHeight,
        );
        bottomPos = (screenSize.height - cutout.top + gap)
            .clamp(bottomSafe, maxBottom);
      }
    }

    final isFirst = _currentIndex == 0;
    final isLast = _currentIndex == widget.steps.length - 1;

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      left: leftPos,
      right: rightPos,
      top: topPos,
      bottom: bottomPos,
      child: canPlaceSide
          ? SizedBox(
              width: cardMaxWidth,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: cardMaxWidth,
                  maxHeight:
                      (screenSize.height - topSafe - bottomSafe).clamp(180.0, 320.0),
                ),
                child: _buildTooltipSurface(step, isFirst, isLast),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: cardMaxWidth,
                  maxHeight:
                      (screenSize.height - topSafe - bottomSafe).clamp(180.0, 320.0),
                ),
                child: _buildTooltipSurface(step, isFirst, isLast),
              ),
            ),
    );
  }

  Widget _buildTooltipSurface(
    SpotlightTourStep step,
    bool isFirst,
    bool isLast,
  ) {
    return Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: const Color(0xFF342D26),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Step pill + Skip action
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF29231C),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'LANGKAH ${_currentIndex + 1} / ${widget.steps.length} · ${step.badge.toUpperCase()}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: _kInterFallback,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.45,
                              color: Color(0xFFE8C868),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: widget.onSkip,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Lewati',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: _kInterFallback,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFB5A692),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 11),

                  // Icon circle (optional) + Title
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (step.icon != null) ...[
                        Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            color: Color(0xFF29231C),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            step.icon,
                            size: 18,
                            color: const Color(0xFFE8C868),
                          ),
                        ),
                        const SizedBox(width: 11),
                      ],
                      Expanded(
                        child: Text(
                          step.title,
                          style: const TextStyle(
                            fontFamily: 'Lora',
                            fontFamilyFallback: _kLoraFallback,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                            color: Color(0xFFF3ECE0),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Explanation text
                  Text(
                    step.description,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: _kInterFallback,
                      fontSize: 12.8,
                      height: 1.48,
                      color: Color(0xFFD4C7B4),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Dots + Navigation buttons
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 5,
                          runSpacing: 4,
                          children: List.generate(widget.steps.length, (i) {
                            final active = i == _currentIndex;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              width: active ? 16 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: active
                                    ? const Color(0xFFE8C868)
                                    : const Color(0xFF6B5D4D),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (!isFirst) ...[
                        OutlinedButton(
                          onPressed: () => _goToStep(_currentIndex - 1),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFE5D5B5),
                            backgroundColor: const Color(0xFF2A241E),
                            side: BorderSide.none,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: const Text(
                            'Kembali',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: _kInterFallback,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      ElevatedButton(
                        onPressed: () {
                          if (isLast) {
                            widget.onFinish();
                          } else {
                            _goToStep(_currentIndex + 1);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD5B87A),
                          foregroundColor: const Color(0xFF231E18),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 9,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          isLast ? 'Mulai' : 'Lanjut',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: _kInterFallback,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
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

class _SpotlightPainter extends CustomPainter {
  final Rect cutoutRect;
  final SpotlightShape shape;
  final double pulseValue;

  const _SpotlightPainter({
    required this.cutoutRect,
    required this.shape,
    required this.pulseValue,
  });

  Path _buildShapePath(Rect rect, SpotlightShape targetShape, double radius) {
    if (targetShape == SpotlightShape.circle) {
      return Path()..addOval(rect);
    }
    return Path()
      ..addRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final fullPath = Path()..addRect(Offset.zero & size);
    final holePath = _buildShapePath(cutoutRect, shape, 8);
    final scrimPath = Path.combine(
      PathOperation.difference,
      fullPath,
      holePath,
    );

    canvas.drawPath(
      scrimPath,
      Paint()..color = Colors.black.withValues(alpha: 0.78),
    );

    final haloExpand = 4.0 + pulseValue * 7.0;
    final haloAlpha = 0.18 + pulseValue * 0.24;
    final haloPath = _buildShapePath(
      cutoutRect.inflate(haloExpand),
      shape,
      8 + haloExpand,
    );
    canvas.drawPath(
      haloPath,
      Paint()
        ..color = const Color(0xFFE8C868).withValues(alpha: haloAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );

    final ringPath = _buildShapePath(cutoutRect, shape, 8);
    canvas.drawPath(
      ringPath,
      Paint()
        ..color = const Color(0xFFE8C868)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter oldDelegate) {
    return oldDelegate.cutoutRect != cutoutRect ||
        oldDelegate.shape != shape ||
        oldDelegate.pulseValue != pulseValue;
  }
}
