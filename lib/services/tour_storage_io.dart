import 'package:flutter/services.dart';

/// Cross-platform IO persistence for first-time onboarding tour status.
///
/// Reuses the native `shared_preferences` channel already bundled via
/// `supabase_flutter` with a safe in-memory fallback.
class TourStorage {
  TourStorage._();

  static const MethodChannel _channel =
      MethodChannel('plugins.flutter.io/shared_preferences');
  static const String _prefKey = 'flutter.lakon_home_tour_seen_v1';
  static const String _onboardingPrefKey =
      'flutter.lakon_welcome_onboarding_seen_v1';
  static bool _memorySeen = false;
  static bool _memoryOnboardingSeen = false;
  static final Map<String, String> _memoryStrings = <String, String>{};

  static Future<String?> getString(String key) async {
    final cached = _memoryStrings[key];
    if (cached != null) return cached;
    try {
      final data = await _channel.invokeMapMethod<String, Object?>('getAll');
      final raw = data?['flutter.$key'];
      if (raw is String) {
        _memoryStrings[key] = raw;
        return raw;
      }
    } catch (_) {
      return cached;
    }
    return null;
  }

  static Future<void> setString(String key, String value) async {
    _memoryStrings[key] = value;
    try {
      await _channel.invokeMethod<bool>(
        'setString',
        <String, Object>{'key': 'flutter.$key', 'value': value},
      );
    } catch (_) {}
  }

  static Future<bool> hasSeenHomeTour() async {
    if (_memorySeen) return true;
    try {
      final data = await _channel.invokeMapMethod<String, Object?>('getAll');
      final seen = data?[_prefKey] == true;
      if (seen) _memorySeen = true;
      return seen;
    } catch (_) {
      return _memorySeen;
    }
  }

  static Future<void> markHomeTourSeen() async {
    _memorySeen = true;
    try {
      await _channel.invokeMethod<bool>(
        'setBool',
        <String, Object>{'key': _prefKey, 'value': true},
      );
    } catch (_) {}
  }

  static Future<bool> hasSeenWelcomeOnboarding() async {
    if (_memoryOnboardingSeen) return true;
    try {
      final data = await _channel.invokeMapMethod<String, Object?>('getAll');
      final seen = data?[_onboardingPrefKey] == true;
      if (seen) _memoryOnboardingSeen = true;
      return seen;
    } catch (_) {
      return _memoryOnboardingSeen;
    }
  }

  static Future<void> markWelcomeOnboardingSeen() async {
    _memoryOnboardingSeen = true;
    try {
      await _channel.invokeMethod<bool>(
        'setBool',
        <String, Object>{'key': _onboardingPrefKey, 'value': true},
      );
    } catch (_) {}
  }
}
