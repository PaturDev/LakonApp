/// Konfigurasi lingkungan aplikasi yang dapat di-override saat build release
/// menggunakan flag `--dart-define` atau `--dart-define-from-file=env.json`.
class AppEnv {
  AppEnv._();

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://oxfzvwebbbemmvrmmuxj.supabase.co',
  );

  static const String supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_fUNN14BwfzumTJPv1raRZQ_lizQhgVp',
  );

  /// Tautan unduhan APK Android untuk tombol khusus Web di halaman Profil.
  /// Tempel link publik file `.apk` (misal dari Supabase Storage, GitHub Releases,
  /// atau Google Drive) di `defaultValue` atau override lewat `--dart-define=ANDROID_APK_URL=...`.
  static const String androidApkDownloadUrl = String.fromEnvironment(
    'ANDROID_APK_URL',
    defaultValue:
        'https://www.mediafire.com/file/b5dtl2r88ghabci/LakonApp..apk',
  );
}
