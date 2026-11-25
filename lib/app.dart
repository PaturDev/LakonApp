import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'features/splash/splash_screen.dart';
import 'services/learning_progress_service.dart';

class LakonApp extends StatefulWidget {
  const LakonApp({super.key});

  @override
  State<LakonApp> createState() => _LakonAppState();
}

class _LakonAppState extends State<LakonApp> with WidgetsBindingObserver {
  final LearningProgressService _progress = LearningProgressService.instance;
  StreamSubscription<AuthState>? _authSub;

  void _applyImmersiveMode() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _applyImmersiveMode();
    // Langsung masuk ke Beranda tanpa menodong login.
    // Jika sesi akun sudah ada, otomatis sinkronkan profil & progres dari Supabase.
    if (Supabase.instance.client.auth.currentSession != null) {
      _progress.syncWithSupabaseIfLoggedIn();
    }

    _authSub =
        Supabase.instance.client.auth.onAuthStateChange.listen((authState) {
      if (authState.session != null) {
        _progress.syncWithSupabaseIfLoggedIn();
      }
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _applyImmersiveMode();
    }
  }

  @override
  void didChangeMetrics() {
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isNotEmpty && views.first.viewInsets.bottom == 0.0) {
      _applyImmersiveMode();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _authSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'LakonApp',
        theme: ThemeData(
          fontFamily: 'Inter',
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF473F34),
          ),
        ),
        builder: (context, child) {
          final media = MediaQuery.of(context);
          final clampedScale = media.textScaler.scale(1.0).clamp(0.88, 1.15);
          return MediaQuery(
            data: media.copyWith(
              textScaler: TextScaler.linear(clampedScale),
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const SplashScreen(),
      ),
    );
  }
}
