/// Non-web stub for browser-specific logic (no-op on Android/iOS).
class WebPlatformHelper {
  WebPlatformHelper._();

  static void setPageTitle(String title) {}

  static void syncTabHash(String slug) {}

  static int? initialTabIndexFromHash(List<String> slugs) => null;

  static void cleanOAuthQueryParams() {}

  static void openExternalUrl(String url) {}

  static Future<String?> pickCompressedAvatarDataUrl() async => null;
}
