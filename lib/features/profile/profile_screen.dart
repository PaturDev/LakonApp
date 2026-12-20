import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/app_env.dart';
import '../../services/learning_progress_service.dart';
import '../../services/web_platform_helper.dart';
import '../../widgets/lakon_avatar.dart';
import '../auth/login_screen.dart';
import '../home/widgets/christmas_hero_effects.dart';
import '../jelajah/temple_monograph_screen.dart';
import 'achievement_detail_screen.dart';
import 'learning_history_screen.dart';
import 'paspor_theme.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onOpenQuiz;
  final VoidCallback? onOpenJelajah;
  final VoidCallback? onBack;
  final bool showBackButton;

  const ProfileScreen({
    super.key,
    this.onOpenQuiz,
    this.onOpenJelajah,
    this.onBack,
    this.showBackButton = false,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final LearningProgressService _progress = LearningProgressService.instance;

  @override
  void initState() {
    super.initState();
    _progress.syncWithSupabaseIfLoggedIn();
  }

  void _openTempleLesson(String templeId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TempleMonographScreen(
          initialTempleId: templeId,
          type: MonographType.sejarah,
        ),
      ),
    );
  }

  void _openHistoryScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const LearningHistoryScreen(),
      ),
    );
  }

  void _openAchievementScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AchievementDetailScreen(),
      ),
    );
  }

  String _previewInitialsFor(String rawName) {
    final parts = rawName
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return _progress.initials;
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  void _showEditProfileSheet() {
    final nameController = TextEditingController(text: _progress.userName);
    final urlController = TextEditingController(
      text: (_progress.avatarUrl != null &&
              _progress.avatarUrl!.startsWith('http'))
          ? _progress.avatarUrl!
          : '',
    );
    String? selectedAvatar = _progress.avatarUrl;
    bool clearAvatar = false;
    bool showUrlField = false;
    bool isSaving = false;

    const presets = <(String, String)>[
      ('Semar', 'assets/images/lakon_semar_badge.png'),
      ('Budaya', 'assets/images/icon_budaya.png'),
      ('Borobudur', 'assets/images/home/borobudurbg.jpeg'),
      ('Prambanan', 'assets/images/home/prambananbg.jpeg'),
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: PasporColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final previewAvatar = clearAvatar ? null : selectedAvatar;
            final previewInitials = _previewInitialsFor(nameController.text);

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                22,
                16,
                22,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: PasporColors.creamBorder,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Ubah profil Paspor Candi',
                    style: TextStyle(
                      fontFamily: 'Lora',
                      fontFamilyFallback: kPasporLoraFallback,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: PasporColors.inkDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Nama dan foto akan langsung ikut tampil di Podium dan daftar Peringkat.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kPasporInterFallback,
                      fontSize: 12,
                      color: PasporColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        width: 66,
                        height: 66,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: PasporColors.creamBorder,
                            width: 1.4,
                          ),
                        ),
                        child: LakonAvatar(
                          avatarUrl: previewAvatar,
                          initials: previewInitials,
                          size: 58,
                          backgroundColor: PasporColors.avatarBg,
                          textColor: PasporColors.inkDark,
                          fontSize: 21,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (kIsWeb)
                              OutlinedButton.icon(
                                onPressed: isSaving
                                    ? null
                                    : () async {
                                        final dataUrl = await WebPlatformHelper
                                            .pickCompressedAvatarDataUrl();
                                        if (dataUrl != null &&
                                            dataUrl.isNotEmpty) {
                                          setSheetState(() {
                                            selectedAvatar = dataUrl;
                                            clearAvatar = false;
                                            showUrlField = false;
                                          });
                                        }
                                      },
                                icon: const Icon(
                                  Icons.photo_library_outlined,
                                  size: 16,
                                ),
                                label: const Text('Pilih Foto'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: PasporColors.inkDark,
                                  side: const BorderSide(
                                    color: PasporColors.creamBorder,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                            OutlinedButton.icon(
                              onPressed: isSaving
                                  ? null
                                  : () => setSheetState(
                                        () => showUrlField = !showUrlField,
                                      ),
                              icon: const Icon(Icons.link_rounded, size: 16),
                              label: const Text('Tautan Foto'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: PasporColors.inkDark,
                                side: const BorderSide(
                                  color: PasporColors.creamBorder,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: isSaving
                                  ? null
                                  : () => setSheetState(() {
                                        selectedAvatar = null;
                                        clearAvatar = true;
                                        showUrlField = false;
                                        urlController.clear();
                                      }),
                              icon: const Icon(
                                Icons.person_outline_rounded,
                                size: 16,
                              ),
                              label: const Text('Inisial'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: PasporColors.inkDark,
                                side: const BorderSide(
                                  color: PasporColors.creamBorder,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Atau pilih ikon Nusantara:',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kPasporInterFallback,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: PasporColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: presets.map((preset) {
                      final isPicked =
                          !clearAvatar && selectedAvatar == preset.$2;
                      return GestureDetector(
                        onTap: isSaving
                            ? null
                            : () => setSheetState(() {
                                  selectedAvatar = preset.$2;
                                  clearAvatar = false;
                                  showUrlField = false;
                                }),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isPicked
                                      ? PasporColors.headerDark
                                      : PasporColors.creamBorder,
                                  width: isPicked ? 2.2 : 1,
                                ),
                              ),
                              child: LakonAvatar(
                                avatarUrl: preset.$2,
                                initials: preset.$1[0],
                                size: 40,
                                backgroundColor: PasporColors.avatarBg,
                                textColor: PasporColors.inkDark,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              preset.$1,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: kPasporInterFallback,
                                fontSize: 10,
                                fontWeight: isPicked
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: PasporColors.inkDark,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  if (showUrlField) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: urlController,
                      onChanged: (v) {
                        final clean = v.trim();
                        setSheetState(() {
                          selectedAvatar = clean.isEmpty ? null : clean;
                          clearAvatar = clean.isEmpty;
                        });
                      },
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: kPasporInterFallback,
                        fontSize: 13,
                        color: PasporColors.inkDark,
                      ),
                      decoration: InputDecoration(
                        labelText: 'URL Foto (https://...)',
                        labelStyle:
                            const TextStyle(color: PasporColors.inkMuted),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.55),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide:
                              const BorderSide(color: PasporColors.creamBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide:
                              const BorderSide(color: PasporColors.creamBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(
                            color: PasporColors.headerDark,
                            width: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  TextField(
                    controller: nameController,
                    maxLength: 40,
                    onChanged: (_) => setSheetState(() {}),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kPasporInterFallback,
                      color: PasporColors.inkDark,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Nama penjelajah',
                      counterText: '',
                      labelStyle: const TextStyle(color: PasporColors.inkMuted),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.55),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide:
                            const BorderSide(color: PasporColors.creamBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide:
                            const BorderSide(color: PasporColors.creamBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(
                          color: PasporColors.headerDark,
                          width: 1.4,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isSaving
                          ? null
                          : () async {
                              final cleanName = nameController.text.trim();
                              if (cleanName.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Nama tidak boleh kosong.'),
                                  ),
                                );
                                return;
                              }
                              if (showUrlField) {
                                final rawUrl = urlController.text.trim();
                                final uri = Uri.tryParse(rawUrl);
                                final validUrl = rawUrl.isEmpty ||
                                    (uri != null &&
                                        (uri.scheme == 'https' ||
                                            uri.scheme == 'http') &&
                                        uri.host.isNotEmpty);
                                if (!validUrl) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Tautan foto harus diawali http:// atau https:// yang valid.',
                                      ),
                                    ),
                                  );
                                  return;
                                }
                              }
                              setSheetState(() => isSaving = true);
                              final messenger = ScaffoldMessenger.of(context);
                              final nav = Navigator.of(ctx);
                              final synced = await _progress.updateProfile(
                                name: cleanName,
                                avatarUrl: clearAvatar ? null : selectedAvatar,
                                clearAvatar: clearAvatar,
                              );
                              nav.pop();
                              messenger.showSnackBar(
                                SnackBar(
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: const Color(0xFF2E2720),
                                  content: Text(
                                    synced
                                        ? 'Profil & peringkat berhasil diperbarui.'
                                        : 'Profil tersimpan lokal (periksa koneksi Supabase).',
                                  ),
                                ),
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: PasporColors.buttonDark,
                        foregroundColor: PasporColors.creamText,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: PasporColors.creamText,
                              ),
                            )
                          : const Text(
                              'Simpan perubahan',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: kPasporInterFallback,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showPassportSettingsSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: PasporColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: PasporColors.creamBorder,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Pengaturan Paspor Candi',
                style: TextStyle(
                  fontFamily: 'Lora',
                  fontFamilyFallback: kPasporLoraFallback,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: PasporColors.inkDark,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: PasporColors.creamBorder),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.auto_stories_outlined,
                      color: PasporColors.headerDark,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Deteksi pembacaan otomatis aktif',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: kPasporInterFallback,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: PasporColors.inkDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Progres tercatat otomatis saat kamu membaca materi Sejarah atau Budaya candi hingga selesai (${_progress.completedCount}/${LearningProgressService.totalTargets} tuntas).',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: kPasporInterFallback,
                              fontSize: 11.5,
                              height: 1.35,
                              color: PasporColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.refresh_rounded,
                  color: PasporColors.inkDark,
                ),
                title: const Text(
                  'Atur ulang progres baca',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kPasporInterFallback,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: PasporColors.inkDark,
                  ),
                ),
                subtitle: const Text(
                  'Mulai kembali dari 0/9 candi',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kPasporInterFallback,
                    fontSize: 11.5,
                    color: PasporColors.inkMuted,
                  ),
                ),
                onTap: () {
                  _progress.resetLocalProgress();
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Progres baca lokal diatur ulang ke 0/9.'),
                      backgroundColor: PasporColors.headerDark,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
              const Divider(color: PasporColors.creamBorder, height: 12),
              if (_progress.isLoggedIn)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.logout_rounded,
                    color: Color(0xFF7B3A2E),
                  ),
                  title: const Text(
                    'Keluar dari akun Google',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kPasporInterFallback,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF7B3A2E),
                    ),
                  ),
                  subtitle: const Text(
                    'Beralih kembali ke mode Penjelajah Tamu',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kPasporInterFallback,
                      fontSize: 11.5,
                      color: PasporColors.inkMuted,
                    ),
                  ),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await _progress.signOutAccount();
                  },
                )
              else
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.login_rounded,
                    color: Color(0xFF3B82F6),
                  ),
                  title: const Text(
                    'Tautkan akun Google',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kPasporInterFallback,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: PasporColors.inkDark,
                    ),
                  ),
                  subtitle: const Text(
                    'Aktifkan Peringkat & simpan progres secara permanen',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kPasporInterFallback,
                      fontSize: 11.5,
                      color: PasporColors.inkMuted,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const LoginScreen(canPopOnClose: true),
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _handleDownloadAndroidApk() {
    HapticFeedback.selectionClick();
    final url = AppEnv.androidApkDownloadUrl.trim();
    if (url.isNotEmpty) {
      WebPlatformHelper.openExternalUrl(url);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFF3E352B),
          behavior: SnackBarBehavior.floating,
          content: Text(
            'Membuka tautan unduhan LakonApp Android (.apk)...',
            style: TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: kPasporInterFallback,
              color: Color(0xFFF5EFE4),
            ),
          ),
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF342D26),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        title: const Row(
          children: [
            Icon(Icons.android_rounded, color: Color(0xFFE8C868), size: 22),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Download Versi Android',
                style: TextStyle(
                  fontFamily: 'Lora',
                  fontFamilyFallback: kPasporLoraFallback,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFF3ECE0),
                ),
              ),
            ),
          ],
        ),
        content: const Text(
          'Tautan file LakonApp (.apk) belum dihubungkan. Setelah build APK selesai dan diunggah (misalnya ke Supabase Storage atau GitHub Releases), tempel tautannya di AppEnv.androidApkDownloadUrl agar tombol ini langsung mengunduh APK.',
          style: TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: kPasporInterFallback,
            fontSize: 12.5,
            height: 1.5,
            color: Color(0xFFD4C7B4),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(
              'Mengerti',
              style: TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: kPasporInterFallback,
                fontWeight: FontWeight.w700,
                color: Color(0xFFE8C868),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWebDownloadAndroidCard() {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Material(
        color: PasporColors.cardDark,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: _handleDownloadAndroidApk,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Color(0xFF28221D),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.android_rounded,
                    size: 21,
                    color: Color(0xFFE8C868),
                  ),
                ),
                const SizedBox(width: 13),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Download Versi Mobile / Android',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: kPasporInterFallback,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: PasporColors.creamText,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Pasang aplikasi LakonApp (.apk) di HP Android',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: kPasporInterFallback,
                          fontSize: 11.5,
                          color: PasporColors.creamMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(
                  Icons.download_rounded,
                  size: 20,
                  color: Color(0xFFE8C868),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _progress,
      builder: (context, _) {
        final completedCount = _progress.completedCount;
        final totalTargets = LearningProgressService.totalTargets;
        final remainingCount = _progress.remainingCount;
        final percent = _progress.progressPercent;
        final nextLesson = _progress.nextRecommendedLesson;
        final isUnlocked = _progress.isPenjagaWarisanUnlocked;

        final screenW = MediaQuery.sizeOf(context).width;
        final isDesktop = screenW >= 960;
        final hasGlobalWebBar = kIsWeb || screenW >= 760;

        return Scaffold(
          backgroundColor: PasporColors.pageDark,
          body: Column(
            children: [
              // 1. Mobile Header Bar (hanya tampil di APK non-Web atau saat pushed)
              if (!hasGlobalWebBar || widget.showBackButton)
                Container(
                  color: PasporColors.headerDark,
                  child: SafeArea(
                    bottom: false,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 780),
                        child: SizedBox(
                          height: 54,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 40,
                                  child: widget.showBackButton
                                      ? IconButton(
                                          onPressed: widget.onBack ??
                                              () => Navigator.maybePop(context),
                                          icon: const Icon(
                                            Icons.chevron_left_rounded,
                                            color: PasporColors.creamText,
                                            size: 26,
                                          ),
                                        )
                                      : null,
                                ),
                                const Expanded(
                                  child: Text(
                                    'Profil',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Lora',
                                      fontFamilyFallback: kPasporLoraFallback,
                                      fontSize: 21,
                                      fontWeight: FontWeight.w500,
                                      color: PasporColors.creamText,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 40,
                                  child: IconButton(
                                    onPressed: _showPassportSettingsSheet,
                                    tooltip: 'Pengaturan Paspor',
                                    icon: const Icon(
                                      Icons.tune_rounded,
                                      color: PasporColors.creamText,
                                      size: 22,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              // 2. Scrollable Paspor Body
              Expanded(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 32),
                  child: isDesktop
                      ? Stack(
                          children: [
                            Container(
                              height: 170,
                              width: double.infinity,
                              color: PasporColors.cream,
                            ),
                            Center(
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 1680),
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    32,
                                    24,
                                    32,
                                    0,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      // Compact Web Header Strip inside Cream Band
                                      Row(
                                        children: [
                                          const Expanded(
                                            child: Text(
                                              'Paspor Candi LakonApp',
                                              style: TextStyle(
                                                fontFamily: 'Lora',
                                                fontFamilyFallback:
                                                    kPasporLoraFallback,
                                                fontSize: 22,
                                                fontWeight: FontWeight.w700,
                                                color: PasporColors.inkDark,
                                              ),
                                            ),
                                          ),
                                          OutlinedButton.icon(
                                            onPressed:
                                                _showPassportSettingsSheet,
                                            icon: const Icon(
                                              Icons.tune_rounded,
                                              size: 16,
                                            ),
                                            label:
                                                const Text('Pengaturan Paspor'),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor:
                                                  PasporColors.inkDark,
                                              backgroundColor:
                                                  const Color(0xFFE7DFCF),
                                              side: BorderSide.none,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 10,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 18),
                                      // 2-Column PC Paspor Dashboard
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            flex: 48,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.stretch,
                                              children: [
                                                _buildPassportCard(
                                                  completedCount:
                                                      completedCount,
                                                  totalTargets: totalTargets,
                                                ),
                                                const SizedBox(height: 18),
                                                _buildMeaningCard(
                                                  completedCount:
                                                      completedCount,
                                                  percent: percent,
                                                ),
                                                if (kIsWeb) ...[
                                                  const SizedBox(height: 16),
                                                  _buildWebDownloadAndroidCard(),
                                                ],
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 24),
                                          Expanded(
                                            flex: 52,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                const Padding(
                                                  padding: EdgeInsets.only(
                                                    left: 4,
                                                    bottom: 10,
                                                  ),
                                                  child: Text(
                                                    'LANGKAH PERJALANANMU',
                                                    style: TextStyle(
                                                      fontFamily: 'Inter',
                                                      fontFamilyFallback:
                                                          kPasporInterFallback,
                                                      fontSize: 10.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      letterSpacing: 0.8,
                                                      color:
                                                          PasporColors.inkMuted,
                                                    ),
                                                  ),
                                                ),
                                                _buildStepsCard(
                                                  completedCount:
                                                      completedCount,
                                                  totalTargets: totalTargets,
                                                  remainingCount:
                                                      remainingCount,
                                                  isUnlocked: isUnlocked,
                                                  nextLesson: nextLesson,
                                                ),
                                                const SizedBox(height: 18),
                                                _buildJourneyCard(
                                                  completedCount:
                                                      completedCount,
                                                  remainingCount:
                                                      remainingCount,
                                                  percent: percent,
                                                  isUnlocked: isUnlocked,
                                                  nextLesson: nextLesson,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Cream Header Band + Overlapping Passport Card
                            Stack(
                              children: [
                                Container(
                                  height: 196,
                                  width: double.infinity,
                                  color: PasporColors.cream,
                                ),
                                if (hasGlobalWebBar && !widget.showBackButton)
                                  Center(
                                    child: ConstrainedBox(
                                      constraints:
                                          const BoxConstraints(maxWidth: 760),
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          20,
                                          14,
                                          20,
                                          0,
                                        ),
                                        child: Row(
                                          children: [
                                            const Expanded(
                                              child: Text(
                                                'Paspor Candi',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontFamily: 'Lora',
                                                  fontFamilyFallback:
                                                      kPasporLoraFallback,
                                                  fontSize: 19,
                                                  fontWeight: FontWeight.w700,
                                                  color: PasporColors.inkDark,
                                                ),
                                              ),
                                            ),
                                            OutlinedButton.icon(
                                              onPressed:
                                                  _showPassportSettingsSheet,
                                              icon: const Icon(
                                                Icons.tune_rounded,
                                                size: 15,
                                              ),
                                              label: const Text('Pengaturan'),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor:
                                                    PasporColors.inkDark,
                                                backgroundColor:
                                                    const Color(0xFFE7DFCF),
                                                side: BorderSide.none,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 12,
                                                  vertical: 8,
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                Center(
                                  child: ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(maxWidth: 760),
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        20,
                                        68,
                                        20,
                                        0,
                                      ),
                                      child: ChristmasSnowCap(
                                        borderRadius: 10,
                                        height: 12,
                                        variant: 1,
                                        child: _buildPassportCard(
                                          completedCount: completedCount,
                                          totalTargets: totalTargets,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 760),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 24),

                                  // Section: LANGKAH PERJALANANMU
                                  const Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 20),
                                    child: Text(
                                      'LANGKAH PERJALANANMU',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontFamilyFallback:
                                            kPasporInterFallback,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.8,
                                        color: PasporColors.creamText,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // Cream Card: 01, 02, 03 Navigation Steps
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                    child: _buildStepsCard(
                                      completedCount: completedCount,
                                      totalTargets: totalTargets,
                                      remainingCount: remainingCount,
                                      isUnlocked: isUnlocked,
                                      nextLesson: nextLesson,
                                    ),
                                  ),
                                  const SizedBox(height: 14),

                                  // Cream Card: MAKNA JEJAK BUDAYAMU
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                    child: _buildMeaningCard(
                                      completedCount: completedCount,
                                      percent: percent,
                                    ),
                                  ),
                                  const SizedBox(height: 18),

                                  // Dark Card: Jejak perjalanan
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                    child: ChristmasSnowCap(
                                      borderRadius: 8,
                                      height: 11,
                                      variant: 2,
                                      child: _buildJourneyCard(
                                        completedCount: completedCount,
                                        remainingCount: remainingCount,
                                        percent: percent,
                                        isUnlocked: isUnlocked,
                                        nextLesson: nextLesson,
                                      ),
                                    ),
                                  ),
                                  if (kIsWeb) ...[
                                    const SizedBox(height: 16),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                      ),
                                      child: _buildWebDownloadAndroidCard(),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPassportCard({
    required int completedCount,
    required int totalTargets,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: PasporColors.cream,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          children: [
            // Watermark emblem halus di kanan
            Positioned(
              right: -12,
              top: 38,
              child: Opacity(
                opacity: 0.045,
                child: LakonEmblemMark(
                  size: 132,
                  color: PasporColors.goldAccent,
                ),
              ),
            ),

            // Bingkai dalam tipis seperti lembar paspor
            Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: PasporColors.creamBorder,
                  width: 1.0,
                ),
              ),
              child: Column(
                children: [
                  // Header Paspor: Logo LAKON + Nomor Paspor
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          LakonEmblemMark(
                            size: 19,
                            color: PasporColors.inkDark,
                          ),
                          SizedBox(width: 7),
                          Text(
                            'LAKON',
                            style: TextStyle(
                              fontFamily: 'Lora',
                              fontFamilyFallback: kPasporLoraFallback,
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              color: PasporColors.inkDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          _progress.passportLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kPasporInterFallback,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.4,
                            color: PasporColors.inkSoft,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Avatar & Identitas User
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: PasporColors.creamBorder,
                            width: 1.2,
                          ),
                        ),
                        child: LakonAvatar(
                          avatarUrl: _progress.avatarUrl,
                          initials: _progress.initials,
                          size: 60,
                          backgroundColor: PasporColors.avatarBg,
                          textColor: PasporColors.inkDark,
                          fontSize: 22,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _progress.userName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Lora',
                                fontFamilyFallback: kPasporLoraFallback,
                                fontSize: 23,
                                fontWeight: FontWeight.w500,
                                color: PasporColors.inkDark,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _progress.userRole,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: kPasporInterFallback,
                                fontSize: 12,
                                color: PasporColors.inkMuted,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Wrap(
                              spacing: 12,
                              runSpacing: 4,
                              children: [
                                GestureDetector(
                                  onTap: _showEditProfileSheet,
                                  child: const Text(
                                    'Ubah profil',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontFamilyFallback: kPasporInterFallback,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: PasporColors.inkDark,
                                      decoration: TextDecoration.underline,
                                      decorationColor: PasporColors.inkDark,
                                    ),
                                  ),
                                ),
                                if (!_progress.isLoggedIn)
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const LoginScreen(
                                            canPopOnClose: true,
                                          ),
                                        ),
                                      );
                                    },
                                    child: const Text(
                                      'Tautkan Google',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontFamilyFallback:
                                            kPasporInterFallback,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF2E66C2),
                                        decoration: TextDecoration.underline,
                                        decorationColor: Color(0xFF2E66C2),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // 3 Kolom Statistik: Poin jelajah | Pelajaran tuntas | Peringkat
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildStatColumn(
                          value: LearningProgressService.formatPoints(
                            _progress.points,
                          ),
                          label: 'Poin jelajah',
                        ),
                      ),
                      Expanded(
                        child: _buildStatColumn(
                          value: '$completedCount / $totalTargets',
                          label: 'Pelajaran\ntuntas',
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: _progress.isLoggedIn
                              ? null
                              : () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const LoginScreen(
                                        canPopOnClose: true,
                                      ),
                                    ),
                                  );
                                },
                          behavior: HitTestBehavior.opaque,
                          child: Opacity(
                            opacity: _progress.isLoggedIn ? 1.0 : 0.45,
                            child: _buildStatColumn(
                              value: _progress.isLoggedIn
                                  ? (_progress.currentRank > 0
                                      ? '#${_progress.currentRank}'
                                      : '—')
                                  : 'Nonaktif',
                              label: _progress.isLoggedIn
                                  ? 'Peringkat'
                                  : 'Peringkat\n(Tautkan akun)',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn({
    required String value,
    required String label,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: const TextStyle(
              fontFamily: 'Lora',
              fontFamilyFallback: kPasporLoraFallback,
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: PasporColors.inkDark,
              height: 1.1,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: kPasporInterFallback,
            fontSize: 11,
            height: 1.3,
            color: PasporColors.inkMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildStepsCard({
    required int completedCount,
    required int totalTargets,
    required int remainingCount,
    required bool isUnlocked,
    required TempleLessonMeta? nextLesson,
  }) {
    final step1Sub = completedCount > 0
        ? '$completedCount pelajaran tuntas · Tinjau kembali materi'
        : 'Belum ada yang tuntas · Mulai baca materi candi';

    final step2Sub = isUnlocked
        ? 'Penjaga Warisan · Telah diraih ($totalTargets/$totalTargets)'
        : 'Penjaga Warisan · Terkunci hingga $totalTargets/$totalTargets';

    final step3Sub = nextLesson != null
        ? '$remainingCount pelajaran tersisa · Mulai dari ${nextLesson.shortName}'
        : 'Semua $totalTargets candi telah tuntas · Tinjau kembali';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: PasporColors.cream,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          _buildStepItem(
            number: 1,
            title: 'Riwayat belajar',
            subtitle: step1Sub,
            onTap: _openHistoryScreen,
          ),
          const SizedBox(height: 18),
          _buildStepItem(
            number: 2,
            title: 'Detail pencapaian',
            subtitle: step2Sub,
            onTap: _openAchievementScreen,
          ),
          const SizedBox(height: 18),
          _buildStepItem(
            number: 3,
            title: 'Lanjutkan belajar',
            subtitle: step3Sub,
            onTap: () => _openTempleLesson(
              nextLesson?.templeId ?? LearningProgressService.lessons.first.templeId,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepItem({
    required int number,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            PasporNumberCircle(number: number, size: 32),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kPasporInterFallback,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: PasporColors.inkDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: kPasporInterFallback,
                      fontSize: 12,
                      color: PasporColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFFE7DFCF),
                borderRadius: BorderRadius.circular(6),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.arrow_forward_rounded,
                size: 15,
                color: PasporColors.inkDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMeaningCard({
    required int completedCount,
    required int percent,
  }) {
    final completedWord =
        LearningProgressService.indonesianNumberWord(completedCount);
    final description = completedCount == 0
        ? 'Sembilan candi menanti untuk dibaca hingga tuntas. Poin dan peringkat mencatat hal berbeda; bonus kuis tidak otomatis membuka Penjaga Warisan atau menambah pelajaran tuntas.'
        : '$completedWord pelajaran tuntas membentuk progres $percent%. Poin dan peringkat mencatat hal berbeda; bonus kuis tidak otomatis membuka Penjaga Warisan atau menambah pelajaran tuntas.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        color: PasporColors.cream,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'MAKNA JEJAK BUDAYAMU',
            style: TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: kPasporInterFallback,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
              color: PasporColors.inkSoft,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Progres dan poin berbeda',
            style: TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: kPasporInterFallback,
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: PasporColors.inkDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: kPasporInterFallback,
              fontSize: 12.5,
              height: 1.48,
              color: PasporColors.inkMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJourneyCard({
    required int completedCount,
    required int remainingCount,
    required int percent,
    required bool isUnlocked,
    required TempleLessonMeta? nextLesson,
  }) {
    final completedHighlights = _progress.recentCompletedHighlights;
    final hasAnyCompleted = completedHighlights.isNotEmpty;
    final displayedTemples = hasAnyCompleted
        ? completedHighlights
        : LearningProgressService.lessons.take(3).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        color: PasporColors.cardDark,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Expanded(
                child: Text(
                  'Jejak perjalanan',
                  style: TextStyle(
                    fontFamily: 'Lora',
                    fontFamilyFallback: kPasporLoraFallback,
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                    color: PasporColors.creamText,
                  ),
                ),
              ),
              GestureDetector(
                onTap: _openHistoryScreen,
                child: const Text(
                  'Lihat semua →',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kPasporInterFallback,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: PasporColors.creamText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            hasAnyCompleted
                ? 'Warisan yang telah kamu kenali.'
                : 'Baca materi candi untuk menandai jejak pertamamu.',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: kPasporInterFallback,
              fontSize: 12.5,
              color: PasporColors.creamMuted,
            ),
          ),
          const SizedBox(height: 20),

          // 3 Lingkaran Pratinjau Candi 3D
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: displayedTemples.map((lesson) {
              final isDone = _progress.isTempleCompleted(lesson.templeId);
              return Expanded(
                child: GestureDetector(
                  onTap: () => _openTempleLesson(lesson.templeId),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Opacity(
                              opacity: isDone ? 1.0 : 0.48,
                              child: Container(
                                width: 64,
                                height: 64,
                                decoration: const BoxDecoration(
                                  color: PasporColors.circleThumbBg,
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(6),
                                child: Image.asset(
                                  lesson.thumb3dAsset,
                                  cacheWidth: kIsWeb ? 160 : null,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.image_outlined,
                                    color: PasporColors.creamMuted,
                                    size: 26,
                                  ),
                                ),
                              ),
                            ),
                            if (!isDone)
                              Positioned(
                                right: -2,
                                bottom: -2,
                                child: Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: PasporColors.pageDark,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: PasporColors.creamMuted
                                          .withValues(alpha: 0.45),
                                      width: 1,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.lock_outline_rounded,
                                    size: 11,
                                    color: PasporColors.creamMuted,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          lesson.shortName,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kPasporInterFallback,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: isDone
                                ? PasporColors.creamText
                                : PasporColors.creamMuted,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          lesson.region,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kPasporInterFallback,
                            fontSize: 11.5,
                            color: PasporColors.creamMuted
                                .withValues(alpha: isDone ? 0.9 : 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 22),

          // Progress bar Menuju Penjaga Warisan
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  isUnlocked
                      ? 'Penjaga Warisan diraih'
                      : 'Menuju Penjaga Warisan',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kPasporInterFallback,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: PasporColors.creamText,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$percent%',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: kPasporInterFallback,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: PasporColors.creamText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: _progress.progressRatio,
              minHeight: 5.5,
              backgroundColor: PasporColors.trackOnDark,
              valueColor: const AlwaysStoppedAnimation<Color>(
                PasporColors.fillOnDark,
              ),
            ),
          ),
          const SizedBox(height: 11),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  isUnlocked
                      ? 'Seluruh 9 candi telah kamu tuntaskan.'
                      : '$remainingCount pelajaran lagi. Teruskan ceritamu.',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kPasporInterFallback,
                    fontSize: 12,
                    color: PasporColors.creamMuted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _openTempleLesson(
                  nextLesson?.templeId ??
                      LearningProgressService.lessons.first.templeId,
                ),
                child: const Text(
                  'Lanjut →',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: kPasporInterFallback,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: PasporColors.creamText,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
