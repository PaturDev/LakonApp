import 'package:flutter/material.dart';
import '../../models/candi_3d_data.dart';
import '../kuis/kuis_screen.dart';
import 'temple_3d_view_screen.dart';
import 'widgets/candi_3d_card.dart';

const List<String> kLoraFallback = ['Georgia', 'serif'];
const List<String> kInterFallback = ['Roboto', 'sans-serif'];

class JelajahScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;
  final VoidCallback? onGoToQuiz;
  final Function(String templeId)? onOpenTempleHistory;
  final bool isActive;
  final bool showBackButton;

  const JelajahScreen({
    super.key,
    this.onBackToHome,
    this.onGoToQuiz,
    this.onOpenTempleHistory,
    this.isActive = true,
    this.showBackButton = false,
  });

  @override
  State<JelajahScreen> createState() => _JelajahScreenState();
}

class _JelajahScreenState extends State<JelajahScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _open3DView(Candi3DItem item) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 340),
        reverseTransitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (context, animation, secondaryAnimation) =>
            Temple3DViewScreen(temple: item),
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
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.975, end: 1.0).animate(curved),
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchQuery.trim().toLowerCase();
    final filteredList = Candi3DItem.list.where((item) {
      if (query.isEmpty) return true;
      final nameMatches = item.name.toLowerCase().contains(query);
      final regionMatches = item.region.toLowerCase().contains(query);
      final catMatches = item.categoryEra.toLowerCase().contains(query);
      return nameMatches || regionMatches || catMatches;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF302B27), // Warm dark charcoal sesuai desain
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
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
                  fontFamilyFallback: kInterFallback,
                  fontSize: 13,
                  color: Color(0xFFF5F0E6),
                ),
                cursorColor: const Color(0xFFB89658),
                decoration: InputDecoration(
                  hintText: 'Cari nama candi',
                  hintStyle: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kInterFallback,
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

            final hasBack = widget.showBackButton || Navigator.canPop(context);
            final VoidCallback handleBack =
                widget.onBackToHome ?? () => Navigator.maybePop(context);

            final Widget backButton = MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: handleBack,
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
            if (hasBack) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: backButton,
              ),
              const SizedBox(height: 12),
            ],
            // Header + Search sejajar 1 baris di Desktop agar semua 9 kartu muat lega!
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sembilan candi. Banyak cerita.',
                          style: TextStyle(
                            fontFamily: 'Lora',
                            fontFamilyFallback: kLoraFallback,
                            fontSize: 30,
                            height: 1.15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFF5F0E6),
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Pilih candi untuk melihat pratinjau 3D dan membaca sejarahnya.',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kInterFallback,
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
              const Text(
                'Sembilan candi.\nBanyak cerita.',
                style: TextStyle(
                  fontFamily: 'Lora',
                  fontFamilyFallback: kLoraFallback,
                  fontSize: 32,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFF5F0E6),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Pilih candi untuk melihat pratinjau 3D dan membaca sejarahnya.',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: kInterFallback,
                  fontSize: 13,
                  height: 1.5,
                  color: Color(0xFFC5BCB2),
                ),
              ),
              const SizedBox(height: 18),
              searchField,
            ],
            SizedBox(height: isDesktop ? 20 : 16),

            // 6. Daftar Kartu Candi Responsif (1 kolom HP / 2 Tablet / 3 PC)
            if (filteredList.isEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(vertical: 40),
                alignment: Alignment.center,
                child: const Text(
                  'Tidak ada candi yang sesuai pencarian.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kInterFallback,
                    fontSize: 13,
                    color: Color(0xFF8C8277),
                  ),
                ),
              ),
            ] else if (gridCols > 1) ...[
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: gridCols,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  mainAxisExtent: 146,
                ),
                itemCount: filteredList.length,
                itemBuilder: (_, idx) {
                  final item = filteredList[idx];
                  return Candi3DCard(
                    key: ValueKey(item.id),
                    item: item,
                    inGrid: true,
                    onOpen3D: () => _open3DView(item),
                  );
                },
              ),
            ] else ...[
              ...filteredList.map((item) {
                return Candi3DCard(
                  key: ValueKey(item.id),
                  item: item,
                  onOpen3D: () => _open3DView(item),
                );
              }),
            ],

            const SizedBox(height: 12),

            // 7. Tombol Aksi Bawah: "Uji pengetahuan sembilan candi →"
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isDesktop ? 420 : double.infinity,
                ),
                child: ElevatedButton(
                  onPressed: widget.onGoToQuiz ??
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const KuisScreen(showBackButtonOnStart: true),
                          ),
                        );
                      },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB89658),
                    foregroundColor: const Color(0xFF221C14),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          'Uji pengetahuan sembilan candi',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kInterFallback,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward_rounded, size: 18),
                    ],
                  ),
                ),
              ),
            ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
