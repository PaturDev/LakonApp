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
}
