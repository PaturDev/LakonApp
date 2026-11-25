import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

class GlbHybridViewer extends StatefulWidget {
  final String src;
  final String alt;
  final bool isActive;
  final ValueChanged<int>? onProgress;
  final VoidCallback? onLoaded;
  final ValueChanged<String>? onError;

  const GlbHybridViewer({
    super.key,
    required this.src,
    required this.alt,
    this.isActive = true,
    this.onProgress,
    this.onLoaded,
    this.onError,
  });

  @override
  State<GlbHybridViewer> createState() => _GlbHybridViewerState();
}

class _GlbHybridViewerState extends State<GlbHybridViewer>
    with AutomaticKeepAliveClientMixin {
  // Menyimpan instance WebViewController di memori agar tidak pernah reload/download ulang
  static WebViewController? _sharedController;
  static String? _loadedSrc;
  static bool _isModelReady = false;

  static ValueChanged<int>? _activeOnProgress;
  static VoidCallback? _activeOnLoaded;
  static ValueChanged<String>? _activeOnError;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _bindCallbacks();
    if (!kIsWeb) {
      _ensureController();
    }
  }

  void _bindCallbacks() {
    _activeOnProgress = widget.onProgress;
    _activeOnLoaded = widget.onLoaded;
    _activeOnError = widget.onError;
  }

  @override
  void didUpdateWidget(covariant GlbHybridViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    _bindCallbacks();
    if (!kIsWeb) {
      if (oldWidget.src != widget.src && widget.src.isNotEmpty) {
        _ensureController();
      } else if (oldWidget.isActive != widget.isActive && _isModelReady) {
        _setAutoRotate(widget.isActive);
      }
    }
  }

  void _setAutoRotate(bool active) {
    final js = active
        ? "var mv = document.getElementById('mv'); if (mv) { mv.setAttribute('auto-rotate', ''); }"
        : "var mv = document.getElementById('mv'); if (mv) { mv.removeAttribute('auto-rotate'); }";
    _sharedController?.runJavaScript(js);
  }

  void _ensureController() {
    // Jika controller sudah ada untuk URL yang sama, langsung pakai tanpa reload!
    if (_sharedController != null && _loadedSrc == widget.src) {
      if (_isModelReady) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            widget.onProgress?.call(100);
            widget.onLoaded?.call();
          }
        });
      }
      return;
    }

    _isModelReady = false;
    _loadedSrc = widget.src;

    final controller = _sharedController ??
        (WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setBackgroundColor(const Color(0x00000000))
          ..setNavigationDelegate(
            NavigationDelegate(
              onNavigationRequest: (NavigationRequest request) {
                final url = request.url;
                if (url == 'about:blank' ||
                    url.startsWith('https://oxfzvwebbbemmvrmmuxj.supabase.co/')) {
                  return NavigationDecision.navigate;
                }
                return NavigationDecision.prevent;
              },
            ),
          )
          ..addJavaScriptChannel(
            'GlbBridge',
            onMessageReceived: (JavaScriptMessage message) {
              final msg = message.message;
              if (msg == 'loaded') {
                _isModelReady = true;
                _activeOnProgress?.call(100);
                _activeOnLoaded?.call();
              } else if (msg.startsWith('progress:')) {
                final pct = int.tryParse(msg.substring('progress:'.length)) ?? 0;
                _activeOnProgress?.call(pct);
              } else if (msg.startsWith('error:')) {
                _activeOnError?.call(msg.substring('error:'.length));
              }
            },
          ));

    if (!kIsWeb && controller.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(kDebugMode);
    }

    _sharedController = controller;
    _loadHtml(controller, widget.src, widget.alt);
  }

  void _loadHtml(WebViewController controller, String src, String alt) {
    final safeSrc = src.replaceAll('"', '&quot;');
    final safeAlt = alt.replaceAll('"', '&quot;');

    final html = '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <script type="module" src="https://ajax.googleapis.com/ajax/libs/model-viewer/3.5.0/model-viewer.min.js"></script>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    html, body {
      width: 100%;
      height: 100%;
      background: transparent;
      overflow: hidden;
      touch-action: none;
    }
    model-viewer {
      width: 100%;
      height: 100%;
      background-color: transparent;
      --poster-color: transparent;
      --progress-bar-color: transparent;
      --progress-bar-height: 0px;
      outline: none;
    }
  </style>
</head>
<body>
  <model-viewer
    id="mv"
    alt="$safeAlt"
    loading="eager"
    camera-controls
    auto-rotate
    minimum-render-scale="0.5"
    shadow-intensity="0.5"
    interaction-prompt="none">
  </model-viewer>
  <script>
    const mv = document.getElementById('mv');
    const MODEL_URL = "$safeSrc";
    const DB_NAME = "Lakon3DCacheDB";
    const STORE_NAME = "models";

    function postBridge(msg) {
      if (window.GlbBridge) {
        window.GlbBridge.postMessage(msg);
      }
    }

    if (mv) {
      mv.addEventListener('progress', (event) => {
        if (event.detail && typeof event.detail.totalProgress === 'number') {
          const pct = Math.round(event.detail.totalProgress * 100);
          postBridge('progress:' + pct);
        }
      });
      mv.addEventListener('load', () => {
        postBridge('loaded');
      });
      mv.addEventListener('error', () => {
        if (mv.src !== MODEL_URL) {
          mv.src = MODEL_URL;
        } else {
          postBridge('error:Gagal memuat model 3D');
        }
      });
    }

    function openCacheDB() {
      return new Promise((resolve, reject) => {
        if (!window.indexedDB) return reject('No IndexedDB');
        const req = indexedDB.open(DB_NAME, 1);
        req.onupgradeneeded = (e) => {
          const db = e.target.result;
          if (!db.objectStoreNames.contains(STORE_NAME)) {
            db.createObjectStore(STORE_NAME);
          }
        };
        req.onsuccess = (e) => resolve(e.target.result);
        req.onerror = (e) => reject(e);
      });
    }

    async function loadModelWithCache() {
      try {
        const db = await openCacheDB();
        const cachedBlob = await new Promise((resolve) => {
          const tx = db.transaction(STORE_NAME, 'readonly');
          const req = tx.objectStore(STORE_NAME).get(MODEL_URL);
          req.onsuccess = () => resolve(req.result || null);
          req.onerror = () => resolve(null);
        });

        if (cachedBlob && cachedBlob.size > 1024) {
          postBridge('progress:100');
          mv.src = URL.createObjectURL(cachedBlob);
          return;
        }

        // Jika belum ada di cache IndexedDB, tampilkan langsung dan simpan ke cache di latar belakang
        mv.src = MODEL_URL;

        fetch(MODEL_URL, { cache: 'force-cache' })
          .then((res) => (res.ok ? res.blob() : null))
          .then((blob) => {
            if (blob && blob.size > 1024) {
              const tx = db.transaction(STORE_NAME, 'readwrite');
              tx.objectStore(STORE_NAME).put(blob, MODEL_URL);
            }
          })
          .catch(() => {});
      } catch (_) {
        mv.src = MODEL_URL;
      }
    }

    loadModelWithCache();
  </script>
</body>
</html>
''';

    controller.loadHtmlString(
      html,
      baseUrl: 'https://oxfzvwebbbemmvrmmuxj.supabase.co/',
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (kIsWeb) {
      return ModelViewer(
        src: widget.src,
        alt: widget.alt,
        loading: Loading.eager,
        autoRotate: widget.isActive,
        cameraControls: true,
        disableZoom: false,
        shadowIntensity: 0.5,
        backgroundColor: Colors.transparent,
        relatedCss: '''
          html, body, model-viewer {
            background: transparent !important;
            background-color: transparent !important;
            --poster-color: transparent !important;
            --progress-bar-color: #B89A59;
          }
        ''',
      );
    }

    final controller = _sharedController;
    if (controller == null) {
      return const SizedBox.shrink();
    }

    final gestureRecognizers = <Factory<OneSequenceGestureRecognizer>>{
      Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
    };

    if (defaultTargetPlatform == TargetPlatform.android) {
      return WebViewWidget.fromPlatformCreationParams(
        params: AndroidWebViewWidgetCreationParams(
          controller: controller.platform,
          displayWithHybridComposition: true,
          gestureRecognizers: gestureRecognizers,
        ),
      );
    }

    return WebViewWidget(
      controller: controller,
      gestureRecognizers: gestureRecognizers,
    );
  }
}
