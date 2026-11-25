import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../models/candi_3d_data.dart';
import 'temple_monograph_screen.dart';
import 'widgets/glb_hybrid_viewer.dart';

const List<String> kLoraFallback = ['Georgia', 'serif'];
const List<String> kInterFallback = ['Roboto', 'sans-serif'];

class Temple3DViewScreen extends StatefulWidget {
  final Candi3DItem temple;
  final VoidCallback? onBack;

  const Temple3DViewScreen({
    super.key,
    required this.temple,
    this.onBack,
  });

  @override
  State<Temple3DViewScreen> createState() => _Temple3DViewScreenState();
}

class _Temple3DViewScreenState extends State<Temple3DViewScreen> {
  // Rotasi interaktif untuk placeholder 3D
  double _rotX = 0.12;
  double _rotY = -0.35;
  bool _useBorobudurGlbFallback = false;

  void _openHistoryScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TempleMonographScreen(
          initialTempleId: widget.temple.id,
          type: MonographType.sejarah,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.temple;
    final hasGlb = item.hasRealGlb || _useBorobudurGlbFallback;
    final activeGlbUrl = hasGlb
        ? (item.modelUrl ?? Candi3DItem.borobudurGlbUrl)
        : null;

    return Scaffold(
      backgroundColor: const Color(0xFF332D28),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        // Gradient latar belakang 3D bernuansa cokelat gelap hangat
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF332D28), // Dark warm taupe atas
              Color(0xFF40382F), // Warm stone brown tengah
              Color(0xFF2A241F), // Dark umber bawah
            ],
            stops: [0.0, 0.48, 0.95],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // 1. Top Header Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Tombol Kembali bulat
                    GestureDetector(
                      onTap: () {
                        if (widget.onBack != null) {
                          widget.onBack!();
                        } else {
                          Navigator.pop(context);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141210).withValues(alpha: 0.85),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF4A423A).withValues(alpha: 0.5),
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFFF6F2EA),
                          size: 18,
                        ),
                      ),
                    ),

                    // Badge Status Model 3D di tengah atas
                    const SizedBox(width: 8),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141210).withValues(alpha: 0.88),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: hasGlb
                                ? const Color(0xFFD4B35A).withValues(alpha: 0.55)
                                : const Color(0xFF6B6258),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              hasGlb
                                  ? Icons.view_in_ar_rounded
                                  : Icons.hourglass_top_rounded,
                              size: 14,
                              color: hasGlb
                                  ? const Color(0xFFE8C868)
                                  : const Color(0xFFC5BCB2),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                hasGlb
                                    ? 'Model 3D'
                                    : 'Pratinjau Arsitektur 3D',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontFamilyFallback: kInterFallback,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: hasGlb
                                      ? const Color(0xFFE8C868)
                                      : const Color(0xFFC5BCB2),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Penyeimbang kanan agar badge Model 3D tetap simetris di tengah
                    const SizedBox(width: 40),
                  ],
                ),
              ),

              // 2. Area Kanvas 3D (Tengah Layar)
              Expanded(
                child: hasGlb
                    // Tampilan Model GLB Nyata dari Supabase (Borobudur)
                    ? Stack(
                        children: [
                          Positioned.fill(
                            child: GlbHybridViewer(
                              key: ValueKey(activeGlbUrl),
                              src: activeGlbUrl!,
                              alt: 'Model 3D ${item.name}',
                              isActive: true,
                            ),
                          ),

                          // Floating Pill Petunjuk Kontrol
                          Positioned(
                            bottom: 12,
                            left: 16,
                            right: 16,
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1A1713).withValues(alpha: 0.88),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFFD4B35A).withValues(alpha: 0.55),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.touch_app_outlined,
                                      size: 14,
                                      color: Color(0xFFE8C868),
                                    ),
                                    SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        'Geser untuk memutar 360° • Cubit untuk zoom',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontFamilyFallback: kInterFallback,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFFE8C868),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    // Tampilan Placeholder 3D Interaktif untuk candi selain Borobudur
                    : _buildInteractive3DPlaceholder(item),
              ),

              // 3. Bottom Sheet Kartu Info Candi & Aksi
              _buildBottomInfoCard(item, hasGlb),
            ],
          ),
        ),
      ),
    );
  }

  /// Placeholder Model 3D Interaktif dengan Transformasi Perspektif Matrix4
  Widget _buildInteractive3DPlaceholder(Candi3DItem item) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final shortest = math.min(constraints.maxWidth, constraints.maxHeight);
        final cardSize = (shortest * 0.54).clamp(168.0, 260.0);
        final glowSize = (cardSize * 1.22).clamp(210.0, 310.0);

        return GestureDetector(
          onPanUpdate: (details) {
            setState(() {
              _rotY += details.delta.dx * 0.01;
              _rotX -= details.delta.dy * 0.01;
              _rotX = _rotX.clamp(-0.4, 0.4);
            });
          },
          child: Container(
            color: Colors.transparent,
            width: double.infinity,
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Lingkaran Cahaya Magis di Latar Belakang
                        Container(
                          width: glowSize,
                          height: glowSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                const Color(0xFFB89A59).withValues(alpha: 0.16),
                                const Color(0xFF5C4E3D).withValues(alpha: 0.12),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),

                        // Objek 3D Isometric Interaktif (Berputar mengikuti sentuhan jari)
                        Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.0015) // Perspektif kedalaman 3D
                            ..rotateX(_rotX)
                            ..rotateY(_rotY),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Pratinjau Struktur Candi 3D
                              Container(
                                width: cardSize,
                                height: cardSize,
                    decoration: BoxDecoration(
                      color: const Color(0xFF28231E).withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFFB89A59),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF120F0C).withValues(alpha: 0.55),
                          blurRadius: 28,
                          offset: const Offset(0, 16),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        item.imageUrl.startsWith('assets/')
                            ? Image.asset(
                                item.imageUrl,
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) => Container(
                                  color: const Color(0xFF2E2722),
                                  child: const Center(
                                    child: Icon(
                                      Icons.account_balance_outlined,
                                      size: 64,
                                      color: Color(0xFFB89A59),
                                    ),
                                  ),
                                ),
                              )
                            : Image.network(
                                item.imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  color: const Color(0xFF2E2722),
                                  child: const Center(
                                    child: Icon(
                                      Icons.account_balance_outlined,
                                      size: 64,
                                      color: Color(0xFFB89A59),
                                    ),
                                  ),
                                ),
                              ),
                        // Grid & Wireframe Overlay Aksen 3D
                        CustomPaint(
                          painter: _IsometricGridPainter(),
                        ),
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  const Color(0xFF1D1814).withValues(alpha: 0.78),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 12,
                          left: 12,
                          right: 12,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: const TextStyle(
                                  fontFamily: 'Lora',
                                  fontFamilyFallback: kLoraFallback,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFF6F2EA),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.region,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFE8C868),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Bayangan 3D Lantai
                  const SizedBox(height: 14),
                  Container(
                    width: cardSize * 0.76,
                    height: 18,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.45),
                          blurRadius: 18,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
                      ],
                    ),
                  ),
                ),

                // Badge Info Kurasi 3D di bawah kanvas (tidak menimpa kartu 3D)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF211C18).withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF4A3E34),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.architecture_rounded,
                          color: Color(0xFFE8C868),
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Digitalisasi Model 3D Sedang Berjalan',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontFamilyFallback: kInterFallback,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFF6F2EA),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'File GLB resmi baru tersedia untuk Candi Borobudur. Untuk ${item.name}, kamu bisa mengamati pratinjau arsitektur isometrik di atas atau uji coba GLB Borobudur.',
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontFamilyFallback: kInterFallback,
                                  fontSize: 10.5,
                                  height: 1.35,
                                  color: Color(0xFFC5BCB2),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _useBorobudurGlbFallback = true;
                            });
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            backgroundColor: const Color(0xFF3A3128),
                            foregroundColor: const Color(0xFFE8C868),
                          ),
                          child: const Text(
                            'Coba GLB',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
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

  /// Kartu Informasi Bawah Candi
  Widget _buildBottomInfoCard(Candi3DItem item, bool hasGlb) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF302B27),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        border: const Border(
          top: BorderSide(color: Color(0xFF4A443E), width: 1.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      '${item.orderNumber} • ${item.region}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: Color(0xFFE5B94E),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      item.categoryEra,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 11,
                        color: Color(0xFFB0A79E),
                      ),
                    ),
                  ),
                ],
              ),
          const SizedBox(height: 6),
          Text(
            item.name,
            style: const TextStyle(
              fontFamily: 'Lora',
              fontFamilyFallback: kLoraFallback,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Color(0xFFF6F2EA),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: kInterFallback,
              fontSize: 12,
              height: 1.45,
              color: Color(0xFFC8C0B6),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _openHistoryScreen,
                  icon: const Icon(Icons.menu_book_outlined, size: 17),
                  label: const Text('Baca Sejarah Lengkap'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB89A59),
                    foregroundColor: const Color(0xFF241E17),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    elevation: 0,
                    textStyle: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kInterFallback,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              if (_useBorobudurGlbFallback) ...[
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _useBorobudurGlbFallback = false;
                    });
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFC5BCB2),
                    side: const BorderSide(color: Color(0xFF52483F)),
                    padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Reset', style: TextStyle(fontSize: 12)),
                ),
              ],
            ],
          ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Painter garis aksen grid 3D untuk kartu placeholder
class _IsometricGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE5C158).withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    // Garis diagonal aksen arsitektur
    for (double i = -size.width; i < size.width * 2; i += 28) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i + size.height * 0.6, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
