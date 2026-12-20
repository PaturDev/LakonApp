import 'package:flutter/material.dart';

/// Ikon aset PNG kustom yang diwarnai ulang mengikuti tema aplikasi.
class LakonAssetIcon extends StatelessWidget {
  static const String home = 'assets/images/icon_home.png';
  static const String budaya = 'assets/images/icon_budaya.png';
  static const String sejarah = 'assets/images/icon_sejarah.png';
  static const String threeD = 'assets/images/icon_3d.png';
  static const String quiz = 'assets/images/icon_quiz.png';

  final String assetPath;
  final double size;
  final Color color;
  final IconData fallbackIcon;

  const LakonAssetIcon(
    this.assetPath, {
    super.key,
    this.size = 20,
    required this.color,
    this.fallbackIcon = Icons.category_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      color: color,
      colorBlendMode: BlendMode.srcIn,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => Icon(
        fallbackIcon,
        size: size,
        color: color,
      ),
    );
  }
}
