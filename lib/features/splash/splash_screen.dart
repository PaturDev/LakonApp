import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../home/home_screen.dart';

/// Halaman pembuka (Splash Screen) memutar video animasi tirai batik & Wayang LAKON
/// lalu beralih mulus dengan efek fade ke [HomeScreen].
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const String _videoAssetPath = 'assets/videos/splashscreen.mp4';

  late final VideoPlayerController _controller;
  Timer? _fallbackTimer;
  bool _isReady = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
    // Pengaman agar aplikasi tidak pernah macet apabila codec video gagal di perangkat tertentu.
    _fallbackTimer = Timer(const Duration(seconds: 7), _goToHome);
    _initVideo();
  }

  Future<void> _initVideo() async {
    _controller = VideoPlayerController.asset(_videoAssetPath);
    try {
      await _controller.initialize();
      await _controller.setLooping(false);
      // Video splash bersifat visual (tanpa audio) dan mute aman untuk Web maupun Android.
      await _controller.setVolume(0.0);
      _controller.addListener(_onVideoTick);

      if (!mounted) return;
      setState(() => _isReady = true);
      await _controller.play();
    } catch (e) {
      debugPrint('Splash video init error: $e');
      Future<void>.delayed(const Duration(milliseconds: 500), _goToHome);
    }
  }

  void _onVideoTick() {
    if (_hasNavigated || !_controller.value.isInitialized) return;
    final duration = _controller.value.duration;
    final position = _controller.value.position;

    if (duration > Duration.zero &&
        (position >= duration - const Duration(milliseconds: 120) ||
            _controller.value.isCompleted)) {
      _goToHome();
    }
  }

  void _goToHome() {
    if (_hasNavigated || !mounted) return;
    _hasNavigated = true;
    _fallbackTimer?.cancel();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 520),
        pageBuilder: (_, _, _) => const HomeScreen(),
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOut,
            ),
            child: child,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _controller.removeListener(_onVideoTick);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final videoSize = _isReady ? _controller.value.size : Size.zero;
    final hasValidSize = videoSize.width > 0 && videoSize.height > 0;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1612),
      body: SizedBox.expand(
        child: AnimatedOpacity(
          opacity: _isReady && hasValidSize ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          child: hasValidSize
              ? ClipRect(
                  child: Transform.scale(
                    // Sedikit overscale 2% + clip keras mencegah artefak tepi GPU/codec di layar tinggi.
                    scale: 1.02,
                    child: FittedBox(
                      fit: BoxFit.cover,
                      clipBehavior: Clip.hardEdge,
                      child: SizedBox(
                        width: videoSize.width,
                        height: videoSize.height,
                        child: VideoPlayer(_controller),
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }
}
