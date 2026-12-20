import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('window')
external JSObject get _window;

/// Cross-platform Web persistence for first-time onboarding tour status.
class TourStorage {
  TourStorage._();

  static const String _homeTourKey = 'lakon_home_tour_seen_v1';
  static const String _onboardingKey = 'lakon_welcome_onboarding_seen_v1';
  static bool _memorySeen = false;
  static bool _memoryOnboardingSeen = false;
  static final Map<String, String> _memoryStrings = <String, String>{};

  static Future<String?> getString(String key) async {
    final cached = _memoryStrings[key];
    if (cached != null) return cached;
    try {
      final storage = _window.getProperty<JSAny?>('localStorage'.toJS);
      if (storage == null || !storage.isA<JSObject>()) return cached;
      final value = (storage as JSObject).callMethod<JSAny?>(
        'getItem'.toJS,
        key.toJS,
      );
      if (value != null && value.isA<JSString>()) {
        final str = (value as JSString).toDart;
        _memoryStrings[key] = str;
        return str;
      }
    } catch (_) {
      return cached;
    }
    return null;
  }

  static Future<void> setString(String key, String value) async {
    _memoryStrings[key] = value;
    try {
      final storage = _window.getProperty<JSAny?>('localStorage'.toJS);
      if (storage == null || !storage.isA<JSObject>()) return;
      (storage as JSObject).callMethod<JSAny?>(
        'setItem'.toJS,
        key.toJS,
        value.toJS,
      );
    } catch (_) {}
  }

  static Future<bool> hasSeenHomeTour() async {
    if (_memorySeen) return true;
    try {
      final storage = _window.getProperty<JSAny?>('localStorage'.toJS);
      if (storage == null || !storage.isA<JSObject>()) return _memorySeen;
      final value = (storage as JSObject).callMethod<JSAny?>(
        'getItem'.toJS,
        _homeTourKey.toJS,
      );
      if (value != null && value.isA<JSString>()) {
        final str = (value as JSString).toDart;
        if (str == '1' || str == 'true') {
          _memorySeen = true;
          return true;
        }
      }
    } catch (_) {
      return _memorySeen;
    }
    return false;
  }

  static Future<void> markHomeTourSeen() async {
    _memorySeen = true;
    try {
      final storage = _window.getProperty<JSAny?>('localStorage'.toJS);
      if (storage == null || !storage.isA<JSObject>()) return;
      (storage as JSObject).callMethod<JSAny?>(
        'setItem'.toJS,
        _homeTourKey.toJS,
        '1'.toJS,
      );
    } catch (_) {}
  }

  static Future<bool> hasSeenWelcomeOnboarding() async {
    if (_memoryOnboardingSeen) return true;
    try {
      final storage = _window.getProperty<JSAny?>('localStorage'.toJS);
      if (storage == null || !storage.isA<JSObject>()) {
        return _memoryOnboardingSeen;
      }
      final value = (storage as JSObject).callMethod<JSAny?>(
        'getItem'.toJS,
        _onboardingKey.toJS,
      );
      if (value != null && value.isA<JSString>()) {
        final str = (value as JSString).toDart;
        if (str == '1' || str == 'true') {
          _memoryOnboardingSeen = true;
          return true;
        }
      }
    } catch (_) {
      return _memoryOnboardingSeen;
    }
    return false;
  }

  static Future<void> markWelcomeOnboardingSeen() async {
    _memoryOnboardingSeen = true;
    try {
      final storage = _window.getProperty<JSAny?>('localStorage'.toJS);
      if (storage == null || !storage.isA<JSObject>()) return;
      (storage as JSObject).callMethod<JSAny?>(
        'setItem'.toJS,
        _onboardingKey.toJS,
        '1'.toJS,
      );
    } catch (_) {}
  }
}
