import 'dart:math' as math;

import 'package:flutter/material.dart';

const List<String> _kFestiveLoraFallback = ['Georgia', 'serif'];
const List<String> _kFestiveInterFallback = ['Roboto', 'sans-serif'];

/// Mengecek apakah sedang berada di periode Natal & Akhir Tahun (15 Des – 3 Jan).
bool isChristmasSeasonNow([DateTime? now]) {
  final target = now ?? DateTime.now();
  return (target.month == 12 && target.day >= 15) ||
      (target.month == 1 && target.day <= 3);
}

class _ParticleSeed {
  final double xFactor;
  final double yPhase;
  final int speedLoops;
  final double radius;
  final double swayAmp;
  final int swayCycles;
  final double alpha;

  const _ParticleSeed({
    required this.xFactor,
    required this.yPhase,
    required this.speedLoops,
    required this.radius,
    required this.swayAmp,
    required this.swayCycles,
    required this.alpha,
  });
}

/// Animasi butiran salju bulat putih sederhana di latar musim Natal.
class ChristmasHeroParticles extends StatefulWidget {
  final bool active;
  final bool showStringLights;
  final int particleCount;
  final int seedOffset;
  final double maxRadius;

  const ChristmasHeroParticles({
    super.key,
    this.active = true,
    this.showStringLights = true,
    this.particleCount = 26,
    this.seedOffset = 0,
    this.maxRadius = 3.2,
  });

  @override
  State<ChristmasHeroParticles> createState() => _ChristmasHeroParticlesState();
}

class _ChristmasHeroParticlesState extends State<ChristmasHeroParticles>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_ParticleSeed> _seeds;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    );
    if (widget.active) {
      _controller.repeat();
    }

    final rng = math.Random(2512 + widget.seedOffset * 97);
    final radiusScale = (widget.maxRadius / 3.2).clamp(0.65, 1.2);
    _seeds = List.generate(widget.particleCount, (i) {
      final isForeground = i % 3 == 0;
      return _ParticleSeed(
        xFactor: rng.nextDouble(),
        yPhase: rng.nextDouble(),
        speedLoops: isForeground ? 2 : 1,
        radius: (isForeground
                ? 2.1 + rng.nextDouble() * 1.1
                : 1.2 + rng.nextDouble() * 0.9) *
            radiusScale,
        swayAmp: 3.0 + rng.nextDouble() * 5.0,
        swayCycles: 1 + rng.nextInt(2),
        alpha: isForeground
            ? 0.52 + rng.nextDouble() * 0.28
            : 0.28 + rng.nextDouble() * 0.26,
      );
    });
  }

  @override
  void didUpdateWidget(covariant ChristmasHeroParticles oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.active && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: TickerMode(
          enabled: widget.active,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                painter: _ChristmasParticlesPainter(
                  progress: _controller.value,
                  seeds: _seeds,
                  showStringLights: widget.showStringLights,
                ),
                size: Size.infinite,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ChristmasParticlesPainter extends CustomPainter {
  final double progress;
  final List<_ParticleSeed> seeds;
  final bool showStringLights;

  const _ChristmasParticlesPainter({
    required this.progress,
    required this.seeds,
    required this.showStringLights,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final snowPaint = Paint()..style = PaintingStyle.fill;
    final lanternPaint = Paint()..style = PaintingStyle.fill;
    final haloPaint = Paint()..style = PaintingStyle.fill;

    if (showStringLights) {
      // Cahaya lentera Natal halus di baris atas (tidak mencolok)
      const bulbCount = 9;
      final wirePaint = Paint()
        ..color = const Color(0xFF3E4C3F).withValues(alpha: 0.55)
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;

      final wirePath = Path();
      for (int i = 0; i < bulbCount; i++) {
        final bx = size.width * ((i + 0.5) / bulbCount);
        final sag = math.sin((i / (bulbCount - 1)) * math.pi) * 6.0 + 3.0;
        if (i == 0) {
          wirePath.moveTo(0, 2);
        }
        wirePath.lineTo(bx, sag);
        if (i == bulbCount - 1) {
          wirePath.lineTo(size.width, 2);
        }
      }
      canvas.drawPath(wirePath, wirePaint);

      for (int i = 0; i < bulbCount; i++) {
        final bx = size.width * ((i + 0.5) / bulbCount);
        final by = math.sin((i / (bulbCount - 1)) * math.pi) * 6.0 + 4.5;
        final twinkle =
            0.55 + 0.45 * math.sin((progress * math.pi * 4) + i * 1.15);
        final Color bulbColor;
        if (i % 3 == 0) {
          bulbColor = const Color(0xFFEAD6A4);
        } else if (i % 3 == 1) {
          bulbColor = const Color(0xFF7FA385);
        } else {
          bulbColor = const Color(0xFFC97870);
        }
        haloPaint.color = bulbColor.withValues(alpha: 0.16 * twinkle);
        canvas.drawCircle(Offset(bx, by), 6.5, haloPaint);
        lanternPaint.color = bulbColor.withValues(alpha: 0.65 * twinkle);
        canvas.drawCircle(Offset(bx, by), 2.1, lanternPaint);
      }
    }

    // Salju bulat putih polos jatuh perlahan tanpa efek pijar/bokeh
    for (final s in seeds) {
      final t = (progress * s.speedLoops + s.yPhase) % 1.0;
      final xBase = s.xFactor * size.width;
      final sway = math.sin((t * math.pi * 2 * s.swayCycles) + s.yPhase * 6.28) *
          s.swayAmp;
      final x = (xBase + sway).clamp(0.0, size.width);
      final y = t * (size.height + 16) - 8;

      snowPaint.color = Colors.white.withValues(alpha: s.alpha);
      canvas.drawCircle(Offset(x, y), s.radius, snowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ChristmasParticlesPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.showStringLights != showStringLights;
}

/// Tumpukan salju bergelombang halus di tepi atas kartu (musim Natal).
class ChristmasSnowCap extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double height;
  final int variant;
  final bool? enabled;
  final bool showFallingSnow;

  const ChristmasSnowCap({
    super.key,
    required this.child,
    this.borderRadius = 8,
    this.height = 11,
    this.variant = 0,
    this.enabled,
    this.showFallingSnow = true,
  });

  @override
  Widget build(BuildContext context) {
    final active = enabled ?? isChristmasSeasonNow();
    if (!active) return child;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Stack(
        children: [
          child,
          if (showFallingSnow)
            Positioned.fill(
              child: ChristmasHeroParticles(
                active: true,
                showStringLights: false,
                particleCount: 14,
                seedOffset: variant + 1,
                maxRadius: 2.5,
              ),
            ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: height + 8,
            child: IgnorePointer(
              child: CustomPaint(
                painter: _WavySnowCapPainter(
                  snowHeight: height,
                  variant: variant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WavySnowCapPainter extends CustomPainter {
  final double snowHeight;
  final int variant;

  const _WavySnowCapPainter({
    required this.snowHeight,
    required this.variant,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    if (w <= 0) return;

    final h = snowHeight;
    final path = Path()..moveTo(0, 0)..lineTo(w, 0);

    // Variasi gelombang salju agar setiap kartu terasa alami dan tidak seragam.
    if (variant % 3 == 0) {
      path
        ..lineTo(w, h * 0.62)
        ..cubicTo(
          w * 0.88, h * 1.18,
          w * 0.72, h * 0.34,
          w * 0.56, h * 0.72,
        )
        ..cubicTo(
          w * 0.42, h * 1.06,
          w * 0.24, h * 0.36,
          w * 0.11, h * 0.92,
        )
        ..quadraticBezierTo(w * 0.04, h * 1.05, 0, h * 0.64);
    } else if (variant % 3 == 1) {
      path
        ..lineTo(w, h * 0.78)
        ..cubicTo(
          w * 0.86, h * 0.38,
          w * 0.68, h * 1.15,
          w * 0.49, h * 0.64,
        )
        ..cubicTo(
          w * 0.31, h * 0.26,
          w * 0.17, h * 1.08,
          0, h * 0.56,
        );
    } else {
      path
        ..lineTo(w, h * 0.52)
        ..cubicTo(
          w * 0.91, h * 1.04,
          w * 0.77, h * 0.96,
          w * 0.62, h * 0.46,
        )
        ..cubicTo(
          w * 0.46, h * 0.98,
          w * 0.28, h * 1.08,
          w * 0.14, h * 0.54,
        )
        ..quadraticBezierTo(w * 0.06, h * 0.78, 0, h * 0.82);
    }
    path.close();

    // Bayangan lembut di bawah tepian salju agar menyatu dengan kartu gelap.
    canvas.drawPath(
      path.shift(const Offset(0, 1.8)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.26)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
    );

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFFCF9F2).withValues(alpha: 0.96),
          const Color(0xFFEBE4D6).withValues(alpha: 0.88),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h + 4));

    canvas.drawPath(path, fillPaint);

    // Kilau tipis di puncak tepi atas kartu.
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(0, 0.7), Offset(w, 0.7), highlightPaint);
  }

  @override
  bool shouldRepaint(covariant _WavySnowCapPainter oldDelegate) {
    return oldDelegate.snowHeight != snowHeight || oldDelegate.variant != variant;
  }
}

/// Kartu sorotan budaya Natal: Candi Plaosan sebagai simbol harmoni & toleransi klasik.
class ChristmasPlaosanHighlightCard extends StatelessWidget {
  final bool isCompact;
  final VoidCallback onTap;

  const ChristmasPlaosanHighlightCard({
    super.key,
    required this.isCompact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(isCompact ? 11 : 13),
          decoration: BoxDecoration(
            color: const Color(0xFF2D3A31),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset(
                  'assets/images/plaosan_kembar.png',
                  width: isCompact ? 76 : 86,
                  height: isCompact ? 44 : 50,
                  cacheWidth: 240,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Image.asset(
                    'assets/images/home/plaosanbg.jpeg',
                    width: isCompact ? 76 : 86,
                    height: isCompact ? 44 : 50,
                    cacheWidth: 240,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6E3535),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.park_outlined,
                            size: 11,
                            color: Color(0xFFF5E6D3),
                          ),
                          SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              'REFLEKSI NATAL · CANDI PLAOSAN',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: _kFestiveInterFallback,
                                fontSize: 9.2,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.45,
                                color: Color(0xFFF5E6D3),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Simbol Harmoni & Toleransi Dua Wangsa',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Lora',
                        fontFamilyFallback: _kFestiveLoraFallback,
                        fontSize: isCompact ? 13.5 : 15,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFF3ECE0),
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Kisah Candi Kembar Plaosan: persatuan budaya lintas keyakinan sejak abad ke-9.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: _kFestiveInterFallback,
                        fontSize: 11.2,
                        height: 1.35,
                        color: Color(0xFFC5D2C7),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFF232E27),
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 15,
                  color: Color(0xFFEAD6A4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
