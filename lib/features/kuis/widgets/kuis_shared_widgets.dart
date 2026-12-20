import 'package:flutter/material.dart';

const List<String> kLoraFallback = ['Georgia', 'serif'];
const List<String> kInterFallback = ['Roboto', 'sans-serif'];

String formatPointNumber(int points) {
  final str = points.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(str[i]);
  }
  return buffer.toString();
}

class KuisTopHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool showBackButton;
  final bool showHelpButton;
  final bool showShareButton;
  final VoidCallback onBack;

  const KuisTopHeader({
    super.key,
    this.title = 'Kuis Candi',
    required this.subtitle,
    required this.onBack,
    this.showBackButton = true,
    this.showHelpButton = false,
    this.showShareButton = false,
  });

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final isDesktop = screenW >= 960;
    final headerMaxW = isDesktop ? 1680.0 : double.infinity;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: headerMaxW),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            isDesktop ? 32 : 18,
            12,
            isDesktop ? 32 : 18,
            10,
          ),
          child: Row(
        children: [
          if (showBackButton) ...[
            GestureDetector(
              onTap: onBack,
              child: Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color(0xFF433C33),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.chevron_left_rounded,
                  color: Color(0xFFD2B77F),
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kInterFallback,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFD8BF8A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kInterFallback,
                    fontSize: 11.5,
                    color: Color(0xFFC5AE81),
                  ),
                ),
              ],
            ),
          ),
          if (showHelpButton)
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Color(0xFF433B31),
                    content: Text(
                      'Pilih salah satu jawaban A/B/C/D lalu ketuk Periksa jawaban.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        color: Color(0xFFF5F1E8),
                      ),
                    ),
                  ),
                );
              },
              child: Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: Color(0xFF3E352B),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Text(
                  '?',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kInterFallback,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFC5AE81),
                  ),
                ),
              ),
            ),
          if (showShareButton)
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Color(0xFF433B31),
                    content: Text(
                      'Tautan papan peringkat disalin!',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        color: Color(0xFFF5F1E8),
                      ),
                    ),
                  ),
                );
              },
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(
                  Icons.share_outlined,
                  color: Color(0xFFD8BF8A),
                  size: 20,
                ),
              ),
            ),
        ],
      ),
        ),
      ),
    );
  }
}

class KuisQuestionImage extends StatelessWidget {
  final String imageUrl;
  final String? badgeText;
  final double height;

  const KuisQuestionImage({
    super.key,
    required this.imageUrl,
    this.badgeText,
    this.height = 155,
  });

  @override
  Widget build(BuildContext context) {
    final hasNetworkUrl =
        imageUrl.startsWith('http://') || imageUrl.startsWith('https://');
    final hasAssetPath = imageUrl.startsWith('assets/');
    final screenWidth = MediaQuery.sizeOf(context).width;
    final responsiveHeight = (screenWidth * 0.42).clamp(height, height + 64.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        children: [
          SizedBox(
            width: double.infinity,
            height: responsiveHeight,
            child: hasNetworkUrl
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Image.asset(
                      'assets/images/home/borobudurbg.jpeg',
                      fit: BoxFit.cover,
                    ),
                  )
                : Image.asset(
                    hasAssetPath
                        ? imageUrl
                        : 'assets/images/home/borobudurbg.jpeg',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: const Color(0xFF494035),
                    ),
                  ),
          ),
          if (badgeText != null && badgeText!.isNotEmpty)
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFCBB17A).withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  badgeText!,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kInterFallback,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: Color(0xFF2B241D),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class KuisPrimaryButton extends StatelessWidget {
  final String label;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final VoidCallback? onTap;

  const KuisPrimaryButton({
    super.key,
    required this.label,
    this.leadingIcon,
    this.trailingIcon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: onTap != null ? 1.0 : 0.55,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: const Color(0xFF3E372E),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leadingIcon != null) ...[
                Icon(leadingIcon, size: 18, color: const Color(0xFFD8BF8A)),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: kInterFallback,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFD8BF8A),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, size: 18, color: const Color(0xFFD8BF8A)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Dialog konfirmasi saat user mencoba meninggalkan halaman kuis yang sedang
/// dikerjakan agar progres jawaban tidak hilang secara tidak sengaja.
/// Mengembalikan `true` jika user yakin keluar, atau `false` jika tetap di kuis.
Future<bool> showLeaveQuizConfirmationDialog(
  BuildContext context, {
  required String destinationLabel,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black.withValues(alpha: 0.68),
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: const Color(0xFF342D26),
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4F383A),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFD99E9E).withValues(alpha: 0.45),
                      width: 1.1,
                    ),
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    size: 27,
                    color: Color(0xFFE5C483),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Keluar dari Kuis?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Lora',
                    fontFamilyFallback: kLoraFallback,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF5EFE6),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Kamu sedang mengerjakan soal kuis. Jika berpindah ke $destinationLabel sekarang, progres jawaban saat ini akan hilang dan kuis harus diulang dari awal.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kInterFallback,
                    fontSize: 12.5,
                    height: 1.5,
                    color: Color(0xFFD4CCC0),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC9AC72),
                      foregroundColor: const Color(0xFF231E18),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 13.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: const Text(
                      'Lanjutkan Kuis',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: const Color(0xFF2B241E),
                      foregroundColor: const Color(0xFFE8B8C0),
                      side: BorderSide(
                        color: const Color(0xFFD99E9E).withValues(alpha: 0.55),
                        width: 1.0,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: Text(
                      'Keluar ke $destinationLabel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kInterFallback,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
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
  return result == true;
}
