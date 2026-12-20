import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/candi_monograph_data.dart';
import '../../services/learning_progress_service.dart';
import '../../widgets/lakon_asset_icon.dart';
import 'temple_monograph_screen.dart';

const List<String> _kLoraFallback = ['Georgia', 'serif'];
const List<String> _kInterFallback = ['Roboto', 'sans-serif'];

/// Halaman pemilihan 9 candi sebelum masuk ke materi Budaya atau Sejarah.
class TempleMonographPickerScreen extends StatefulWidget {
  final MonographType type;

  const TempleMonographPickerScreen({
    super.key,
    required this.type,
  });

  @override
  State<TempleMonographPickerScreen> createState() =>
      _TempleMonographPickerScreenState();
}

class _TempleMonographPickerScreenState
    extends State<TempleMonographPickerScreen> {
  final TextEditingController _searchController = TextEditingController();
  final LearningProgressService _progress = LearningProgressService.instance;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openMonograph(CandiMonograph temple) {
    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 340),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (context, animation, secondaryAnimation) =>
            TempleMonographScreen(
          initialTempleId: temple.id,
          type: widget.type,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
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
  }

  @override
  Widget build(BuildContext context) {
    final isBudaya = widget.type == MonographType.budaya;
    final sectionKey = isBudaya ? 'budaya' : 'sejarah';
    final categoryLabel = isBudaya ? 'Budaya' : 'Sejarah';
    final query = _searchQuery.trim().toLowerCase();

    final filtered = CandiMonograph.list.where((item) {
      if (query.isEmpty) return true;
      return item.name.toLowerCase().contains(query) ||
          item.shortName.toLowerCase().contains(query) ||
          item.regionLocation.toLowerCase().contains(query) ||
          item.subtitle.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF302B27),
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: _progress,
          builder: (context, _) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final isPc = width >= 1080;
                final isTablet = width >= 680 && !isPc;
                final isDesktop = isPc || isTablet;
                final isCompact = width < 375;
                final hPad = isPc
                    ? 32.0
                    : (isTablet ? 24.0 : (isCompact ? 16.0 : 20.0));
                final maxWidth = isPc ? 1680.0 : double.infinity;
                final gridCols = isPc ? 3 : (isTablet ? 2 : 1);

                final Widget searchField = Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF494035),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: _kInterFallback,
                      fontSize: 13,
                      color: Color(0xFFF5F0E6),
                    ),
                    cursorColor: const Color(0xFFB89658),
                    decoration: InputDecoration(
                      hintText: 'Cari candi untuk $categoryLabel',
                      hintStyle: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: _kInterFallback,
                        fontSize: 12.5,
                        color: Color(0xFF8C8277),
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 19,
                        color: Color(0xFF8C8277),
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? GestureDetector(
                              onTap: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                              child: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: Color(0xFF8C8277),
                              ),
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                  ),
                );

                return Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: ListView(
                      physics: const ClampingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        hPad,
                        isDesktop ? 20 : 14,
                        hPad,
                        28,
                      ),
                      children: [
                        Row(
                          children: [
                            MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: GestureDetector(
                                onTap: () => Navigator.maybePop(context),
                                behavior: HitTestBehavior.opaque,
                                child: Container(
                                  width: 38,
                                  height: 38,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF494035),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.chevron_left_rounded,
                                    color: Color(0xFFD8BF8A),
                                    size: 24,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF3E352B),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    LakonAssetIcon(
                                      isBudaya
                                          ? LakonAssetIcon.budaya
                                          : LakonAssetIcon.sejarah,
                                      size: 14,
                                      color: const Color(0xFFE8C868),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        'Materi $categoryLabel · 9 Candi',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontFamilyFallback: _kInterFallback,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFFE6D4AE),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        if (isDesktop)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Pilih Candi — $categoryLabel',
                                      style: const TextStyle(
                                        fontFamily: 'Lora',
                                        fontFamilyFallback: _kLoraFallback,
                                        fontSize: 30,
                                        height: 1.15,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFFF5F0E6),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      isBudaya
                                          ? 'Pilih salah satu dari 9 candi untuk mempelajari kosmologi, relief, dan nilai budayanya.'
                                          : 'Pilih salah satu dari 9 candi untuk membaca kronika dinasti, prasasti, dan jejak sejarahnya.',
                                      style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontFamilyFallback: _kInterFallback,
                                        fontSize: 13,
                                        height: 1.45,
                                        color: Color(0xFFC5BCB2),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 24),
                              SizedBox(width: 340, child: searchField),
                            ],
                          )
                        else ...[
                          Text(
                            'Pilih Candi\n$categoryLabel',
                            style: const TextStyle(
                              fontFamily: 'Lora',
                              fontFamilyFallback: _kLoraFallback,
                              fontSize: 30,
                              height: 1.15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFF5F0E6),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            isBudaya
                                ? 'Pilih candi yang ingin kamu jelajahi makna budaya dan reliefnya.'
                                : 'Pilih candi yang ingin kamu baca kisah sejarah dan prasastinya.',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: _kInterFallback,
                              fontSize: 13,
                              height: 1.45,
                              color: Color(0xFFC5BCB2),
                            ),
                          ),
                          const SizedBox(height: 16),
                          searchField,
                        ],
                        SizedBox(height: isDesktop ? 20 : 16),

                        if (filtered.isEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            alignment: Alignment.center,
                            child: const Text(
                              'Tidak ada candi yang sesuai pencarian.',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: _kInterFallback,
                                fontSize: 13,
                                color: Color(0xFF8C8277),
                              ),
                            ),
                          )
                        else if (gridCols > 1)
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: gridCols,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              mainAxisExtent: 146,
                            ),
                            itemCount: filtered.length,
                            itemBuilder: (_, idx) {
                              final temple = filtered[idx];
                              return _MonographTempleCard(
                                temple: temple,
                                categoryLabel: categoryLabel,
                                isDone: _progress.isSectionRead(
                                  temple.id,
                                  sectionKey,
                                ),
                                inGrid: true,
                                onTap: () => _openMonograph(temple),
                              );
                            },
                          )
                        else
                          ...filtered.map((temple) {
                            return _MonographTempleCard(
                              temple: temple,
                              categoryLabel: categoryLabel,
                              isDone: _progress.isSectionRead(
                                temple.id,
                                sectionKey,
                              ),
                              inGrid: false,
                              onTap: () => _openMonograph(temple),
                            );
                          }),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _MonographTempleCard extends StatelessWidget {
  final CandiMonograph temple;
  final String categoryLabel;
  final bool isDone;
  final bool inGrid;
  final VoidCallback onTap;

  const _MonographTempleCard({
    required this.temple,
    required this.categoryLabel,
    required this.isDone,
    required this.inGrid,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isLarge = screenWidth >= 400;
    final thumbWidth = isLarge ? 114.0 : 100.0;
    final thumbHeight = isLarge ? 102.0 : 92.0;

    return Container(
      margin: inGrid ? EdgeInsets.zero : const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF494035),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SizedBox(
                    width: thumbWidth,
                    height: thumbHeight,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          temple.imageAsset,
                          fit: BoxFit.cover,
                          cacheWidth: kIsWeb ? 360 : null,
                          errorBuilder: (_, _, _) => Container(
                            color: const Color(0xFF342D26),
                            child: const Icon(
                              Icons.image_outlined,
                              color: Color(0xFFD5B87A),
                            ),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.35),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        temple.regionLocation.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: _kInterFallback,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: Color(0xFFCBB282),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        temple.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Lora',
                          fontFamilyFallback: _kLoraFallback,
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFF6F1E8),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        temple.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: _kInterFallback,
                          fontSize: 11.5,
                          color: Color(0xFFC5BCB0),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isDone) ...[
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 14,
                              color: Color(0xFFE8C868),
                            ),
                            const SizedBox(width: 5),
                          ],
                          Flexible(
                            child: Text(
                              isDone
                                  ? '$categoryLabel tuntas'
                                  : 'Baca $categoryLabel',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: _kInterFallback,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isDone
                                    ? const Color(0xFFE8C868)
                                    : const Color(0xFFE6D4AE),
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 13,
                            color: isDone
                                ? const Color(0xFFE8C868)
                                : const Color(0xFFE6D4AE),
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
