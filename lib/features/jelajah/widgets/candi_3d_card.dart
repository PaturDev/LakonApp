import 'package:flutter/material.dart';
import '../../../models/candi_3d_data.dart';

const List<String> kLoraFallback = ['Georgia', 'serif'];
const List<String> kInterFallback = ['Roboto', 'sans-serif'];

class Candi3DCard extends StatelessWidget {
  final Candi3DItem item;
  final VoidCallback onOpen3D;

  const Candi3DCard({
    super.key,
    required this.item,
    required this.onOpen3D,
  });

  @override
  Widget build(BuildContext context) {
    final isAsset = item.imageUrl.startsWith('assets/');
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isLarge = screenWidth >= 400;
    final thumbWidth = isLarge ? 118.0 : 104.0;
    final thumbHeight = isLarge ? 104.0 : 94.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF494035),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF7D6E59).withValues(alpha: 0.65),
          width: 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onOpen3D,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Sisi Kiri: Pratinjau 3D Pre-rendered PNG Transparan (ringan 60 FPS, tanpa kotak bingkai)
                SizedBox(
                  width: thumbWidth,
                  height: thumbHeight,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Bayangan lembut di bawah objek 3D
                      Positioned(
                        bottom: 4,
                        child: Container(
                          width: 78,
                          height: 12,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(100),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.32),
                                blurRadius: 12,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Gambar 3D transparan pre-render
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: isAsset
                              ? Image.asset(
                                  item.imageUrl,
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.medium,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Center(
                                    child: Icon(
                                      Icons.view_in_ar_rounded,
                                      color: Color(0xFFC8A870),
                                      size: 40,
                                    ),
                                  ),
                                )
                              : Image.network(
                                  item.imageUrl,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Center(
                                    child: Icon(
                                      Icons.view_in_ar_rounded,
                                      color: Color(0xFFC8A870),
                                      size: 40,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),

                // Sisi Kanan: Info Candi & Navigasi 3D
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Nomor urut & Kawasan
                      Text(
                        '${item.orderNumber} / ${item.region}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: kInterFallback,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: Color(0xFFCBB282),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),

                      // Nama Candi
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontFamily: 'Lora',
                          fontFamilyFallback: kLoraFallback,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFF6F1E8),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),

                      // Kategori & Era
                      Text(
                        item.categoryEra,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: kInterFallback,
                          fontSize: 11.5,
                          color: Color(0xFFC5BCB0),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),

                      // Tombol Teks "Jelajahi sejarah →"
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              'Jelajahi sejarah',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: kInterFallback,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFE6D4AE),
                              ),
                            ),
                          ),
                          SizedBox(width: 5),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 13,
                            color: Color(0xFFE6D4AE),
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
      ),
    );
  }
}
