/// Konfigurasi Google Sign-In Native di dalam aplikasi (tanpa redirect ke browser).
class GoogleAuthConfig {
  GoogleAuthConfig._();

  /// Tempel Web Client ID dari Google Cloud Console (tipe Web application) di sini.
  /// Contoh: '1234567890-abcdefg.apps.googleusercontent.com'
  static const String webClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '844291532083-44l27lcf9o3ghvjvmjkt5outkcviiphq.apps.googleusercontent.com',
  );

  static bool get isConfigured =>
      webClientId.isNotEmpty &&
      !webClientId.contains('PASTE_WEB_CLIENT_ID') &&
      webClientId.endsWith('.apps.googleusercontent.com');
}
