import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Palet warna dan tipografi khusus sistem Paspor Candi LAKON
/// (Profil · Detail pencapaian · Riwayat belajar).
class PasporColors {
  PasporColors._();

  static const Color headerDark = Color(0xFF433A31);
  static const Color pageDark = Color(0xFF2C2620);
  static const Color cardDark = Color(0xFF423930);
  static const Color buttonDark = Color(0xFF463D33);

  static const Color cream = Color(0xFFEFE6D5);
  static const Color creamBorder = Color(0xFFDFD3BC);
  static const Color avatarBg = Color(0xFFD7CBB3);
  static const Color trackOnCream = Color(0xFFDDD1BB);
  static const Color trackOnDark = Color(0xFF2B251F);
  static const Color fillOnDark = Color(0xFFD8C8AA);

  static const Color inkDark = Color(0xFF2B241D);
  static const Color inkMuted = Color(0xFF5D5347);
  static const Color inkSoft = Color(0xFF776B5B);

  static const Color creamText = Color(0xFFEFE6D5);
  static const Color creamMuted = Color(0xFFCBBFA9);
  static const Color goldAccent = Color(0xFF9F8860);
  static const Color circleThumbBg = Color(0xFF142129);
}

const List<String> kPasporLoraFallback = ['Georgia', 'serif'];
const List<String> kPasporInterFallback = ['Roboto', 'sans-serif'];

/// Lambang empat kelopak khas LAKON di kartu Paspor Candi.
class LakonEmblemMark extends StatelessWidget {
  final double size;
  final Color color;

  const LakonEmblemMark({
    super.key,
    this.size = 22,
    this.color = PasporColors.inkDark,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _LakonEmblemPainter(color),
    );
  }
}

class _LakonEmblemPainter extends CustomPainter {
  final Color color;
  _LakonEmblemPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.46;

    for (int i = 0; i < 4; i++) {
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate((math.pi / 4) + (i * math.pi / 2));

      final path = Path()
        ..moveTo(0, -size.width * 0.06)
        ..quadraticBezierTo(r * 0.44, -r * 0.55, 0, -r)
        ..quadraticBezierTo(-r * 0.44, -r * 0.55, 0, -size.width * 0.06)
        ..close();

      canvas.drawPath(path, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _LakonEmblemPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Lingkaran nomor bernomor gelap (`01`, `02`, `03`, dst.) pada daftar Paspor.
class PasporNumberCircle extends StatelessWidget {
  final int number;
  final double size;

  const PasporNumberCircle({
    super.key,
    required this.number,
    this.size = 32,
  });

  @override
  Widget build(BuildContext context) {
    final label = number.toString().padLeft(2, '0');
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: PasporColors.buttonDark,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontFamilyFallback: kPasporInterFallback,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: PasporColors.cream,
        ),
      ),
    );
  }
}

/// Header gelap untuk sub-halaman Paspor (`Pencapaian` & `Riwayat belajar`).
class PasporSubScreenHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onBack;

  const PasporSubScreenHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: PasporColors.headerDark,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 18, 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: onBack,
                  icon: const Icon(
                    Icons.chevron_left_rounded,
                    color: PasporColors.creamText,
                    size: 28,
                  ),
                  tooltip: 'Kembali',
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontFamily: 'Lora',
                          fontFamilyFallback: kPasporLoraFallback,
                          fontSize: 25,
                          fontWeight: FontWeight.w500,
                          color: PasporColors.creamText,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: kPasporInterFallback,
                          fontSize: 12,
                          color: PasporColors.creamMuted,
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
}
