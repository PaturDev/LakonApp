import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/google_auth_config.dart';
import '../../services/learning_progress_service.dart';

const List<String> _kLoraFallback = ['Georgia', 'serif'];
const List<String> _kInterFallback = ['Roboto', 'sans-serif'];

class LoginScreen extends StatefulWidget {
  /// Bernilai `true` jika layar ini dibuka dari dalam aplikasi (saat Tamu ingin menautkan akun).
  final bool canPopOnClose;

  const LoginScreen({
    super.key,
    this.canPopOnClose = true,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  static bool _googleInitialized = false;

  final LearningProgressService _progress = LearningProgressService.instance;
  late final AnimationController _floatController;
  StreamSubscription<AuthState>? _authSub;
  bool _isSigningIn = false;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);

    _authSub =
        Supabase.instance.client.auth.onAuthStateChange.listen((authState) {
      if (!mounted) return;
      if (authState.session != null) {
        setState(() => _isSigningIn = false);
        _progress.syncWithSupabaseIfLoggedIn();
        if (widget.canPopOnClose && Navigator.canPop(context)) {
          Navigator.pop(context, true);
        }
      }
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _floatController.dispose();
    super.dispose();
  }

  Future<void> _signInWithGoogle() async {
    if (_isSigningIn) return;
    HapticFeedback.lightImpact();

    if (!kIsWeb && !GoogleAuthConfig.isConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Web Client ID belum diisi. Tempel Web Client ID Google Cloud ke lib/services/google_auth_config.dart terlebih dahulu.',
            style: TextStyle(fontFamily: 'Inter'),
          ),
          backgroundColor: Color(0xFF5A342B),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isSigningIn = true);

    try {
      if (kIsWeb) {
        await Supabase.instance.client.auth.signInWithOAuth(
          OAuthProvider.google,
          redirectTo: GoogleAuthConfig.resolvedWebRedirectUrl,
          authScreenLaunchMode: LaunchMode.platformDefault,
        );
        return;
      }

      if (!_googleInitialized) {
        await GoogleSignIn.instance.initialize(
          serverClientId: GoogleAuthConfig.webClientId,
        );
        _googleInitialized = true;
      }

      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        throw Exception(
          'Perangkat ini tidak mendukung popup login Google native.',
        );
      }

      final googleUser = await GoogleSignIn.instance.authenticate(
        scopeHint: const ['email', 'profile'],
      );
      final idToken = googleUser.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw Exception(
          'ID Token Google kosong. Pastikan Web Client ID & SHA-1 Android sudah terdaftar di Google Cloud Console.',
        );
      }

      final authorization = await googleUser.authorizationClient
          .authorizationForScopes(const ['email', 'profile']);

      await Supabase.instance.client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: authorization?.accessToken,
      );

      await _progress.syncWithSupabaseIfLoggedIn();
      if (!mounted) return;
      setState(() => _isSigningIn = false);
      if (widget.canPopOnClose && Navigator.canPop(context)) {
        Navigator.pop(context, true);
      }
    } on GoogleSignInException catch (e) {
      if (!mounted) return;
      setState(() => _isSigningIn = false);
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal login Google: ${e.description ?? e.code.name}',
            style: const TextStyle(fontFamily: 'Inter'),
          ),
          backgroundColor: const Color(0xFF5A342B),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSigningIn = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal login Google: $e',
            style: const TextStyle(fontFamily: 'Inter'),
          ),
          backgroundColor: const Color(0xFF5A342B),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _continueAsGuest() {
    HapticFeedback.selectionClick();
    _progress.enterAsGuest();
    if (widget.canPopOnClose && Navigator.canPop(context)) {
      Navigator.pop(context, false);
    }
  }

  void _showLegalNotice(String title, String content) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFEFE6D5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Lora',
                fontFamilyFallback: _kLoraFallback,
                fontSize: 19,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2B241D),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              content,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: _kInterFallback,
                fontSize: 12.5,
                height: 1.5,
                color: Color(0xFF5D5347),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF473F34),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF494136),
              Color(0xFF423A30),
              Color(0xFF3E362C),
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= 880;
              final isShort = constraints.maxHeight < 680;
              final isLarge =
                  constraints.maxHeight >= 780 || constraints.maxWidth >= 400;

              final Widget authActionColumn = Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'LakonApp',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Lora',
                      fontFamilyFallback: _kLoraFallback,
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFB99A5B),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Jelajahi dengan Nyaman.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Lora',
                      fontFamilyFallback: _kLoraFallback,
                      fontSize: isDesktop
                          ? 32
                          : (isShort ? 24 : (isLarge ? 29 : 27)),
                      fontWeight: FontWeight.w700,
                      height: 1.18,
                      color: const Color(0xFFC8A865),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'Buka gerbang 9 mahakarya candi, relief\ninteraktif & arsip 3D secara instan.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: _kInterFallback,
                        fontSize: 13.5,
                        height: 1.5,
                        color: Color(0xFF938B7E),
                      ),
                    ),
                  ),
                  SizedBox(height: isShort ? 24 : 34),
                  _buildGoogleSignInButton(),
                  const SizedBox(height: 18),
                  _buildOrDivider(),
                  const SizedBox(height: 14),
                  GestureDetector(
                    onTap: _continueAsGuest,
                    behavior: HitTestBehavior.opaque,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 12,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              'Tetap sebagai Penjelajah Tamu',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: _kInterFallback,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF8A8174),
                              ),
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: Color(0xFF8A8174),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _buildLegalFooter(),
                ],
              );

              if (isDesktop) {
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(28),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 920),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(36, 28, 36, 36),
                        decoration: BoxDecoration(
                          color: const Color(0xFF362F27),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.canPopOnClose)
                              Align(
                                alignment: Alignment.centerRight,
                                child: IconButton(
                                  onPressed: () => Navigator.pop(context),
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    color: Color(0xFFD8CEBE),
                                  ),
                                  tooltip: 'Tutup',
                                ),
                              ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  flex: 46,
                                  child: Center(
                                    child: _buildEmblemCluster(
                                      isShort: false,
                                      isLarge: true,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 32),
                                Expanded(
                                  flex: 54,
                                  child: authActionColumn,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }

              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            isLarge ? 28 : 24,
                            12,
                            isLarge ? 28 : 24,
                            20,
                          ),
                          child: Column(
                            children: [
                              if (widget.canPopOnClose)
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: IconButton(
                                    onPressed: () => Navigator.pop(context),
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      color: Color(0xFFD8CEBE),
                                    ),
                                    tooltip: 'Tutup',
                                  ),
                                )
                              else
                                SizedBox(height: isShort ? 12 : 28),
                              const Spacer(flex: 2),
                              _buildEmblemCluster(
                                isShort: isShort,
                                isLarge: isLarge,
                              ),
                              const Spacer(flex: 2),
                              authActionColumn,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildEmblemCluster({
    required bool isShort,
    required bool isLarge,
  }) {
    final medallionSize = isShort ? 184.0 : (isLarge ? 232.0 : 212.0);

    return AnimatedBuilder(
      animation: _floatController,
      builder: (context, _) {
        final t = Curves.easeInOutSine.transform(_floatController.value);
        final floatY = (t - 0.5) * 6.0;

        return SizedBox(
          width: isLarge ? 300 : 280,
          height: isShort ? 230 : (isLarge ? 274 : 256),
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              // Ambient glow kanan atas (sage lembut)
              Positioned(
                right: 2,
                top: 2,
                child: Container(
                  width: 142,
                  height: 142,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFFAAB4A2).withValues(alpha: 0.26),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // Ambient glow kiri bawah (amber hangat)
              Positioned(
                left: 6,
                bottom: 4,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFFC5A85C).withValues(alpha: 0.26),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // Floating tile kiri atas: Ikon Naskah Hijau
              Positioned(
                left: 22,
                top: 24 - (floatY * 0.6),
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4D4437),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.description_outlined,
                    color: Color(0xFF17A368),
                    size: 23,
                  ),
                ),
              ),

              // Bintang kecil oranye atas
              Positioned(
                top: 18,
                right: 98,
                child: Icon(
                  Icons.star_rounded,
                  size: 13,
                  color: const Color(0xFFE08B44).withValues(alpha: 0.9),
                ),
              ),

              // Bintang 4 sudut kecil kiri bawah
              Positioned(
                left: 34,
                bottom: 70,
                child: CustomPaint(
                  size: const Size.square(11),
                  painter: _SparkleStarPainter(const Color(0xFFD99526)),
                ),
              ),

              // Floating tile kanan atas: Ikon Stupa / Candi Terracotta
              Positioned(
                right: 22,
                top: 10 + (floatY * 0.7),
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4B4236),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_outlined,
                    color: Color(0xFFB85E19),
                    size: 25,
                  ),
                ),
              ),

              // Medali Utama Semar LAKONAPP JAWA TENGAH
              Transform.translate(
                offset: Offset(0, floatY * 0.4),
                child: Container(
                  width: medallionSize,
                  height: medallionSize,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF3F372E),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.35),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/lakon_semar_badge.png',
                      cacheWidth: kIsWeb ? 360 : null,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Center(
                        child: Icon(
                          Icons.person_outline_rounded,
                          size: 54,
                          color: Color(0xFFE0C083),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Floating badge kuning emas berkilau di kanan bawah medali
              Positioned(
                right: 26,
                bottom: 20 - (floatY * 0.6),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFF6C136),
                        Color(0xFFE59F17),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: CustomPaint(
                    size: const Size.square(17),
                    painter: _SparkleStarPainter(Colors.white),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGoogleSignInButton() {
    return Material(
      color: const Color(0xFF3B82F6),
      borderRadius: BorderRadius.circular(8),
      elevation: 0,
      child: InkWell(
        onTap: _isSigningIn ? null : _signInWithGoogle,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 54,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: _isSigningIn
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Color(0xFF3B82F6),
                          ),
                        )
                      : CustomPaint(
                          size: const Size.square(20),
                          painter: _GoogleLogoPainter(),
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 46),
                child: Text(
                  _isSigningIn
                      ? 'Membuka pilihan akun...'
                      : 'Lanjutkan dengan Google',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: _kInterFallback,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1,
              color: const Color(0xFFAFA79A).withValues(alpha: 0.45),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3.5),
            decoration: BoxDecoration(
              color: const Color(0xFFEBE7E0),
              borderRadius: BorderRadius.circular(3),
            ),
            child: const Text(
              'ATAU',
              style: TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: _kInterFallback,
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: Color(0xFF6B645A),
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 1,
              color: const Color(0xFFAFA79A).withValues(alpha: 0.45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegalFooter() {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text(
          'Dengan melanjutkan, Anda menyetujui ',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: _kInterFallback,
            fontSize: 10.5,
            height: 1.5,
            color: Color(0xFF938B7E),
          ),
        ),
        GestureDetector(
          onTap: () => _showLegalNotice(
            'Ketentuan Layanan LAKON',
            'LakonApp menyediakan materi edukasi sejarah, budaya, dan visualisasi 3D candi Jawa Tengah untuk pembelajaran publik. Poin jelajah dan peringkat tersimpan pada akun yang ditautkan.',
          ),
          child: const Text(
            'Ketentuan Layanan',
            style: TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: _kInterFallback,
              fontSize: 10.5,
              height: 1.5,
              color: Color(0xFF7B7367),
              decoration: TextDecoration.underline,
              decorationColor: Color(0xFF7B7367),
            ),
          ),
        ),
        const Text(
          ' dan ',
          style: TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: _kInterFallback,
            fontSize: 10.5,
            height: 1.5,
            color: Color(0xFF938B7E),
          ),
        ),
        GestureDetector(
          onTap: () => _showLegalNotice(
            'Kebijakan Privasi CANDI',
            'Saat masuk menggunakan Google, aplikasi hanya menyimpan nama tampilan, foto profil, progres baca candi, dan poin kuis pada basis data Supabase proyek secara aman.',
          ),
          child: const Text(
            'Kebijakan Privasi',
            style: TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: _kInterFallback,
              fontSize: 10.5,
              height: 1.5,
              color: Color(0xFF7B7367),
              decoration: TextDecoration.underline,
              decorationColor: Color(0xFF7B7367),
            ),
          ),
        ),
        const Text(
          ' CANDI.',
          style: TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: _kInterFallback,
            fontSize: 10.5,
            height: 1.5,
            color: Color(0xFF938B7E),
          ),
        ),
      ],
    );
  }
}

/// Vector 4-point sparkle star.
class _SparkleStarPainter extends CustomPainter {
  final Color color;
  _SparkleStarPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;
    final inner = r * 0.26;

    final path = Path()
      ..moveTo(cx, cy - r)
      ..quadraticBezierTo(cx + inner, cy - inner, cx + r, cy)
      ..quadraticBezierTo(cx + inner, cy + inner, cx, cy + r)
      ..quadraticBezierTo(cx - inner, cy + inner, cx - r, cy)
      ..quadraticBezierTo(cx - inner, cy - inner, cx, cy - r)
      ..close();

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SparkleStarPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Crisp vector 4-color Google 'G' mark.
class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.21;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: (size.width - stroke) / 2,
    );

    Paint arcPaint(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    canvas.drawArc(
      rect,
      -math.pi * 0.78,
      math.pi * 0.56,
      false,
      arcPaint(const Color(0xFFEA4335)),
    );
    canvas.drawArc(
      rect,
      math.pi * 0.78,
      math.pi * 0.44,
      false,
      arcPaint(const Color(0xFFFBBC05)),
    );
    canvas.drawArc(
      rect,
      math.pi * 0.22,
      math.pi * 0.56,
      false,
      arcPaint(const Color(0xFF34A853)),
    );
    canvas.drawArc(
      rect,
      -math.pi * 0.06,
      math.pi * 0.30,
      false,
      arcPaint(const Color(0xFF4285F4)),
    );

    final barHeight = stroke * 0.92;
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.50,
        (size.height - barHeight) / 2,
        size.width * 0.46,
        barHeight,
      ),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
