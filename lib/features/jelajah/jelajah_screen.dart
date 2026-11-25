import 'package:flutter/material.dart';
import '../../models/candi_3d_data.dart';
import 'temple_3d_view_screen.dart';
import 'widgets/candi_3d_card.dart';

const List<String> kLoraFallback = ['Georgia', 'serif'];
const List<String> kInterFallback = ['Roboto', 'sans-serif'];

class JelajahScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;
  final VoidCallback? onGoToQuiz;
  final Function(String templeId)? onOpenTempleHistory;
  final bool isActive;

  const JelajahScreen({
    super.key,
    this.onBackToHome,
    this.onGoToQuiz,
    this.onOpenTempleHistory,
    this.isActive = true,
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
      MaterialPageRoute(
        builder: (context) => Temple3DViewScreen(
          temple: item,
        ),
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
            final isCompact = constraints.maxWidth < 375;
            final hPad = isCompact ? 16.0 : 20.0;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView(
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 28),
                  children: [
            // 2. Judul Besar Sesuai Screenshot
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

            // 3. Sub-deskripsi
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
            const SizedBox(height: 20),

            // 4. Kolom Pencarian
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF494035),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFF6B5E4E).withValues(alpha: 0.6),
                  width: 1,
                ),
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
            ),
            const SizedBox(height: 16),

            // 6. Daftar Kartu Candi Sesuai Desain (Membuka Tampilan 3D saat dipencet)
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
            ElevatedButton(
              onPressed: widget.onGoToQuiz,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB89658),
                foregroundColor: const Color(0xFF221C14),
                padding: const EdgeInsets.symmetric(vertical: 16),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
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
