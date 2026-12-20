import 'package:flutter/foundation.dart';

/// Konfigurasi Google Sign-In Native (Android/iOS) & OAuth Redirect URL (Web).
class GoogleAuthConfig {
  GoogleAuthConfig._();

  /// Web Client ID dari Google Cloud Console (tipe Web application).
  static const String webClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue:
        '844291532083-44l27lcf9o3ghvjvmjkt5outkcviiphq.apps.googleusercontent.com',
  );

  /// Override opsional URL redirect OAuth Web saat build release, misal:
  /// `--dart-define=WEB_AUTH_REDIRECT_URL=https://lakonapp.vercel.app`
  /// Jika kosong, otomatis mengikuti origin aktif browser (`Uri.base.origin`),
  /// sehingga jalan di `http://localhost:PORT` maupun domain produksi.
  static const String webRedirectUrl = String.fromEnvironment(
    'WEB_AUTH_REDIRECT_URL',
    defaultValue: '',
  );

  /// URL redirect aman untuk Supabase OAuth di Flutter Web.
  static String? get resolvedWebRedirectUrl {
    if (!kIsWeb) return null;
    final configured = webRedirectUrl.trim();
    if (configured.isNotEmpty) return configured;
    final origin = Uri.base.origin;
    if (origin.startsWith('http://') || origin.startsWith('https://')) {
      return origin;
    }
    return null;
  }

  static bool get isConfigured =>
      webClientId.isNotEmpty &&
      !webClientId.contains('PASTE_WEB_CLIENT_ID') &&
      webClientId.endsWith('.apps.googleusercontent.com');
}
