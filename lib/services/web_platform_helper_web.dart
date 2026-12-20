import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:math' as math;

@JS('document')
external JSObject get _document;

@JS('window')
external JSObject get _window;

/// Dedicated Web browser logic: tab title sync, URL hash routing, and
/// PKCE OAuth callback URL cleanup.
class WebPlatformHelper {
  WebPlatformHelper._();

  static void setPageTitle(String title) {
    try {
      _document.setProperty('title'.toJS, title.toJS);
    } catch (_) {}
  }

  static void syncTabHash(String slug) {
    try {
      final location = _window.getProperty<JSAny?>('location'.toJS);
      final history = _window.getProperty<JSAny?>('history'.toJS);
      if (location == null ||
          !location.isA<JSObject>() ||
          history == null ||
          !history.isA<JSObject>()) {
        return;
      }
      final locObj = location as JSObject;
      final histObj = history as JSObject;
      final pathname =
          (locObj.getProperty<JSAny?>('pathname'.toJS) as JSString?)?.toDart ??
              '/';
      final search =
          (locObj.getProperty<JSAny?>('search'.toJS) as JSString?)?.toDart ??
              '';
      final currentHash =
          (locObj.getProperty<JSAny?>('hash'.toJS) as JSString?)?.toDart ?? '';
      final targetHash = '#$slug';
      if (currentHash == targetHash) return;
      final nextUrl = '$pathname$search$targetHash';
      final currentState = histObj.getProperty<JSAny?>('state'.toJS);
      histObj.callMethod<JSAny?>(
        'replaceState'.toJS,
        currentState,
        ''.toJS,
        nextUrl.toJS,
      );
    } catch (_) {}
  }

  static int? initialTabIndexFromHash(List<String> slugs) {
    try {
      final location = _window.getProperty<JSAny?>('location'.toJS);
      if (location == null || !location.isA<JSObject>()) return null;
      final rawHash =
          ((location as JSObject).getProperty<JSAny?>('hash'.toJS) as JSString?)
                  ?.toDart ??
              '';
      final clean = rawHash.replaceFirst('#', '').trim().toLowerCase();
      if (clean.isEmpty) return null;
      final idx = slugs.indexOf(clean);
      return idx >= 0 ? idx : null;
    } catch (_) {
      return null;
    }
  }

  /// Menghapus parameter `?code=...` setelah callback PKCE Google OAuth selesai
  /// agar refresh browser tidak mencoba menukar ulang kode lama.
  static void cleanOAuthQueryParams() {
    try {
      final location = _window.getProperty<JSAny?>('location'.toJS);
      final history = _window.getProperty<JSAny?>('history'.toJS);
      if (location == null ||
          !location.isA<JSObject>() ||
          history == null ||
          !history.isA<JSObject>()) {
        return;
      }
      final locObj = location as JSObject;
      final search =
          (locObj.getProperty<JSAny?>('search'.toJS) as JSString?)?.toDart ??
              '';
      if (!search.contains('code=') && !search.contains('error=')) return;
      final pathname =
          (locObj.getProperty<JSAny?>('pathname'.toJS) as JSString?)?.toDart ??
              '/';
      final hash =
          (locObj.getProperty<JSAny?>('hash'.toJS) as JSString?)?.toDart ?? '';
      final histObj = history as JSObject;
      final currentState = histObj.getProperty<JSAny?>('state'.toJS);
      histObj.callMethod<JSAny?>(
        'replaceState'.toJS,
        currentState,
        ''.toJS,
        '$pathname$hash'.toJS,
      );
    } catch (_) {}
  }

  /// Membuka tautan eksternal / unduhan APK secara aman di tab baru browser.
  static void openExternalUrl(String url) {
    final trimmed = url.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty) {
      return;
    }
    try {
      _window.callMethod<JSAny?>(
        'open'.toJS,
        trimmed.toJS,
        '_blank'.toJS,
        'noopener,noreferrer'.toJS,
      );
    } catch (_) {}
  }

  /// Membuka file picker gambar di browser, memotong persegi 160×160,
  /// lalu mengembalikan Data URI JPEG terkompresi agar ringan disimpan ke Supabase.
  static Future<String?> pickCompressedAvatarDataUrl() {
    final completer = Completer<String?>();
    try {
      final input = _document.callMethod<JSObject>(
        'createElement'.toJS,
        'input'.toJS,
      );
      input.setProperty('type'.toJS, 'file'.toJS);
      input.setProperty('accept'.toJS, 'image/*'.toJS);

      void finish(String? value) {
        if (!completer.isCompleted) {
          completer.complete(value);
        }
      }

      input.callMethod<JSAny?>(
        'addEventListener'.toJS,
        'cancel'.toJS,
        ((JSAny? _) => finish(null)).toJS,
      );

      input.callMethod<JSAny?>(
        'addEventListener'.toJS,
        'change'.toJS,
        ((JSAny? _) {
          try {
            final files = input.getProperty<JSAny?>('files'.toJS);
            if (files == null || !files.isA<JSObject>()) {
              finish(null);
              return;
            }
            final file = (files as JSObject).callMethod<JSAny?>('item'.toJS, 0.toJS);
            if (file == null || !file.isA<JSObject>()) {
              finish(null);
              return;
            }
            final sizeProp = (file as JSObject).getProperty<JSAny?>('size'.toJS);
            if (sizeProp != null &&
                sizeProp.isA<JSNumber>() &&
                (sizeProp as JSNumber).toDartDouble > 15 * 1024 * 1024) {
              finish(null);
              return;
            }

            final urlApi = _window.getProperty<JSAny?>('URL'.toJS);
            if (urlApi == null || !urlApi.isA<JSObject>()) {
              finish(null);
              return;
            }
            final objUrl = (urlApi as JSObject)
                .callMethod<JSString>('createObjectURL'.toJS, file);

            final img = _document.callMethod<JSObject>(
              'createElement'.toJS,
              'img'.toJS,
            );

            img.callMethod<JSAny?>(
              'addEventListener'.toJS,
              'error'.toJS,
              ((JSAny? _) {
                urlApi.callMethod<JSAny?>('revokeObjectURL'.toJS, objUrl);
                finish(null);
              }).toJS,
            );

            img.callMethod<JSAny?>(
              'addEventListener'.toJS,
              'load'.toJS,
              ((JSAny? _) {
                try {
                  final naturalW =
                      (img.getProperty<JSNumber>('naturalWidth'.toJS)).toDartDouble;
                  final naturalH =
                      (img.getProperty<JSNumber>('naturalHeight'.toJS)).toDartDouble;
                  if (naturalW <= 0 || naturalH <= 0) {
                    urlApi.callMethod<JSAny?>('revokeObjectURL'.toJS, objUrl);
                    finish(null);
                    return;
                  }

                  const targetSide = 160;
                  final canvas = _document.callMethod<JSObject>(
                    'createElement'.toJS,
                    'canvas'.toJS,
                  );
                  canvas.setProperty('width'.toJS, targetSide.toJS);
                  canvas.setProperty('height'.toJS, targetSide.toJS);
                  final ctx = canvas.callMethod<JSObject>(
                    'getContext'.toJS,
                    '2d'.toJS,
                  );

                  final cropSide = math.min(naturalW, naturalH);
                  final sx = (naturalW - cropSide) * 0.5;
                  final sy = (naturalH - cropSide) * 0.5;

                  ctx.callMethodVarArgs<JSAny?>('drawImage'.toJS, [
                    img,
                    sx.toJS,
                    sy.toJS,
                    cropSide.toJS,
                    cropSide.toJS,
                    0.toJS,
                    0.toJS,
                    targetSide.toJS,
                    targetSide.toJS,
                  ]);

                  final dataUrl = canvas
                      .callMethod<JSString>(
                        'toDataURL'.toJS,
                        'image/jpeg'.toJS,
                        0.82.toJS,
                      )
                      .toDart;
                  urlApi.callMethod<JSAny?>('revokeObjectURL'.toJS, objUrl);
                  finish(dataUrl);
                } catch (_) {
                  urlApi.callMethod<JSAny?>('revokeObjectURL'.toJS, objUrl);
                  finish(null);
                }
              }).toJS,
            );

            img.setProperty('src'.toJS, objUrl);
          } catch (_) {
            finish(null);
          }
        }).toJS,
      );

      input.callMethod<JSAny?>('click'.toJS);
    } catch (_) {
      if (!completer.isCompleted) {
        completer.complete(null);
      }
    }
    return completer.future;
  }
}
