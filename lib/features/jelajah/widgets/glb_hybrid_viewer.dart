import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../../../models/candi_3d_data.dart';
import 'web_html_iframe.dart';

class GlbHybridViewer extends StatefulWidget {
  final String src;
  final String alt;
  final bool isActive;
  final List<Candi3DHotspot> hotspots;
  final String? selectedHotspotId;
  final ValueChanged<int>? onProgress;
  final VoidCallback? onLoaded;
  final ValueChanged<String>? onError;
  final ValueChanged<String>? onHotspotSelected;

  const GlbHybridViewer({
    super.key,
    required this.src,
    required this.alt,
    this.isActive = true,
    this.hotspots = const [],
    this.selectedHotspotId,
    this.onProgress,
    this.onLoaded,
    this.onError,
    this.onHotspotSelected,
  });

  @override
  State<GlbHybridViewer> createState() => _GlbHybridViewerState();
}

class _GlbHybridViewerState extends State<GlbHybridViewer>
    with AutomaticKeepAliveClientMixin {
  static int _channelSeq = 0;
  static WebViewController? _sharedController;
  static String? _loadedSrc;
  static String _loadedHotspotsKey = '';
  static bool _isModelReady = false;

  static ValueChanged<int>? _activeOnProgress;
  static VoidCallback? _activeOnLoaded;
  static ValueChanged<String>? _activeOnError;
  static ValueChanged<String>? _activeOnHotspotSelected;

  late final String _channelId;
  String _webHtmlCache = '';
  String _webSignature = '';

  String get _hotspotsSignature =>
      widget.hotspots.map((h) => '${h.id}:${h.rx}:${h.ry}:${h.rz}').join('|');

  @override
  bool get wantKeepAlive => !kIsWeb;

  @override
  void initState() {
    super.initState();
    _channelId = 'ext_${_channelSeq++}';
    _bindCallbacks();
    if (kIsWeb) {
      _webSignature = '${widget.src}|$_hotspotsSignature';
      _webHtmlCache = _buildViewerHtml(
        _channelId,
        widget.src,
        widget.alt,
        widget.hotspots,
      );
    } else {
      _ensureController();
    }
  }

  void _bindCallbacks() {
    _activeOnProgress = widget.onProgress;
    _activeOnLoaded = widget.onLoaded;
    _activeOnError = widget.onError;
    _activeOnHotspotSelected = widget.onHotspotSelected;
  }

  @override
  void didUpdateWidget(covariant GlbHybridViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    _bindCallbacks();

    final sig = '${widget.src}|$_hotspotsSignature';
    if (kIsWeb) {
      if (_webSignature != sig && widget.src.isNotEmpty) {
        _webSignature = sig;
        _webHtmlCache = _buildViewerHtml(
          _channelId,
          widget.src,
          widget.alt,
          widget.hotspots,
        );
      }
      return;
    }

    final sourceChanged =
        oldWidget.src != widget.src && widget.src.isNotEmpty;
    final hotspotsChanged =
        _loadedHotspotsKey != _hotspotsSignature && widget.src.isNotEmpty;

    if (sourceChanged || hotspotsChanged) {
      _ensureController();
    } else {
      if (oldWidget.isActive != widget.isActive && _isModelReady) {
        _setAutoRotate(widget.isActive && widget.selectedHotspotId == null);
      }
      if (oldWidget.selectedHotspotId != widget.selectedHotspotId &&
          _isModelReady) {
        _applyCameraSelection(widget.selectedHotspotId);
      }
    }
  }

  void _handleBridgeMessage(String msg) {
    if (msg == 'loaded') {
      _isModelReady = true;
      _activeOnProgress?.call(100);
      _activeOnLoaded?.call();
    } else if (msg.startsWith('progress:')) {
      final pct = int.tryParse(msg.substring('progress:'.length)) ?? 0;
      _activeOnProgress?.call(pct);
    } else if (msg.startsWith('hotspot:')) {
      final id = msg.substring('hotspot:'.length);
      _activeOnHotspotSelected?.call(id);
    } else if (msg.startsWith('error:')) {
      _activeOnError?.call(msg.substring('error:'.length));
    }
  }

  void _setAutoRotate(bool active) {
    final js = active
        ? "var mv = document.getElementById('mv'); if (mv) { mv.setAttribute('auto-rotate', ''); }"
        : "var mv = document.getElementById('mv'); if (mv) { mv.removeAttribute('auto-rotate'); }";
    _sharedController?.runJavaScript(js);
  }

  void _applyCameraSelection(String? hotspotId) {
    if (hotspotId == null || hotspotId.isEmpty) {
      _sharedController?.runJavaScript(
        'if (window.resetCameraView) { window.resetCameraView(); }',
      );
    } else {
      final safeId = jsonEncode(hotspotId);
      _sharedController?.runJavaScript(
        'if (window.focusHotspotById) { window.focusHotspotById($safeId); }',
      );
    }
  }

  void _ensureController() {
    final sig = _hotspotsSignature;
    if (_sharedController != null &&
        _loadedSrc == widget.src &&
        _loadedHotspotsKey == sig) {
      if (_isModelReady) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            widget.onProgress?.call(100);
            widget.onLoaded?.call();
            if (widget.selectedHotspotId != null) {
              _applyCameraSelection(widget.selectedHotspotId);
            }
          }
        });
      }
      return;
    }

    _isModelReady = false;
    _loadedSrc = widget.src;
    _loadedHotspotsKey = sig;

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
              _handleBridgeMessage(message.message);
            },
          ));

    if (!kIsWeb && controller.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(kDebugMode);
    }

    _sharedController = controller;
    controller.loadHtmlString(
      _buildViewerHtml(_channelId, widget.src, widget.alt, widget.hotspots),
      baseUrl: 'https://oxfzvwebbbemmvrmmuxj.supabase.co/',
    );
  }

  String _buildViewerHtml(
    String channelId,
    String src,
    String alt,
    List<Candi3DHotspot> hotspots,
  ) {
    final channelJson = jsonEncode(channelId);
    final safeSrcJson = jsonEncode(src);
    final safeAltAttr = const HtmlEscape().convert(alt);
    final hotspotsJson = jsonEncode(hotspots.map((h) => h.toJson()).toList());

    return '''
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
      overscroll-behavior: none;
      touch-action: none;
      user-select: none;
      -webkit-user-select: none;
    }
    model-viewer {
      width: 100%;
      height: 100%;
      background-color: transparent;
      --poster-color: transparent;
      --progress-bar-color: transparent;
      --progress-bar-height: 0px;
      --min-hotspot-opacity: 0.62;
      outline: none;
    }
    @keyframes hsPulse {
      0%, 100% { box-shadow: 0 0 0 3px rgba(232, 200, 104, 0.24); }
      50% { box-shadow: 0 0 0 6px rgba(232, 200, 104, 0.50); }
    }
    .hotspot {
      display: inline-flex;
      align-items: center;
      gap: 6px;
      min-height: 28px;
      padding: 5px 10px 5px 7px;
      border-radius: 999px;
      border: 1.5px solid rgba(232, 200, 104, 0.94);
      background: rgba(24, 20, 16, 0.90);
      color: #F6F2EA;
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
      font-size: 11.5px;
      font-weight: 600;
      letter-spacing: 0.15px;
      box-shadow: 0 4px 12px rgba(0, 0, 0, 0.45);
      cursor: pointer;
      transform: translate(-50%, -50%);
      transition: transform 0.18s ease, background 0.18s ease, border-color 0.18s ease;
      white-space: nowrap;
      pointer-events: auto;
    }
    .hotspot .dot {
      width: 9px;
      height: 9px;
      border-radius: 50%;
      background: #E8C868;
      box-shadow: 0 0 0 3px rgba(232, 200, 104, 0.28);
      animation: hsPulse 2.1s ease-in-out infinite;
      flex-shrink: 0;
    }
    .hotspot.portal {
      border-color: #FFD977;
      background: linear-gradient(135deg, rgba(64, 48, 28, 0.94), rgba(28, 22, 16, 0.94));
      color: #FFE79C;
    }
    .hotspot.portal .dot {
      background: #FFB84D;
      box-shadow: 0 0 0 4px rgba(255, 184, 77, 0.34);
    }
    .hotspot.active {
      background: #E8C868;
      color: #1F1A14;
      border-color: #FFF4D4;
      transform: translate(-50%, -50%) scale(1.08);
      z-index: 10;
    }
    .hotspot.active .dot {
      background: #1F1A14;
      box-shadow: none;
    }
  </style>
</head>
<body>
  <model-viewer
    id="mv"
    alt="$safeAltAttr"
    loading="eager"
    camera-controls
    auto-rotate
    interpolation-decay="105"
    minimum-render-scale="0.5"
    shadow-intensity="0.55"
    interaction-prompt="none">
  </model-viewer>
  <script>
    const mv = document.getElementById('mv');
    const CHANNEL_ID = $channelJson;
    const MODEL_URL = $safeSrcJson;
    const HOTSPOTS_DATA = $hotspotsJson;
    const DB_NAME = "Lakon3DCacheDB";
    const STORE_NAME = "models";
    const IS_NATIVE_WEBVIEW = Boolean(window.GlbBridge && typeof window.GlbBridge.postMessage === 'function');
    const IS_MOBILE_WEB = !IS_NATIVE_WEBVIEW && (/Mobi|Android|iPhone|iPad|iPod/i.test(navigator.userAgent) || window.innerWidth < 768);
    const worldPositions = {};
    let isModelReady = false;
    let activeObjectUrl = null;

    if (mv && IS_MOBILE_WEB) {
      mv.setAttribute('shadow-intensity', '0');
    }

    function revokeActiveObjectUrl() {
      if (activeObjectUrl) {
        try { URL.revokeObjectURL(activeObjectUrl); } catch (_) {}
        activeObjectUrl = null;
      }
    }

    function disposeViewer() {
      revokeActiveObjectUrl();
      if (mv) {
        try {
          mv.removeAttribute('auto-rotate');
          mv.src = '';
        } catch (_) {}
      }
    }
    window.addEventListener('pagehide', disposeViewer);
    window.addEventListener('beforeunload', disposeViewer);

    function postBridge(msg) {
      if (window.GlbBridge && typeof window.GlbBridge.postMessage === 'function') {
        window.GlbBridge.postMessage(msg);
      } else if (window.parent && window.parent !== window) {
        window.parent.postMessage({ channel: CHANNEL_ID, message: msg }, '*');
      }
    }

    function buildHotspotButtons() {
      if (!mv || !Array.isArray(HOTSPOTS_DATA)) return;
      for (const h of HOTSPOTS_DATA) {
        const btn = document.createElement('button');
        btn.type = 'button';
        btn.className = 'hotspot' + (h.isPortal ? ' portal' : '');
        btn.slot = 'hotspot-' + h.id;
        btn.dataset.hotspotId = h.id;
        btn.setAttribute('data-position', '0m 0m 0m');
        btn.setAttribute('data-normal', h.nx + 'm ' + h.ny + 'm ' + h.nz + 'm');

        const dot = document.createElement('span');
        dot.className = 'dot';
        const lbl = document.createElement('span');
        lbl.textContent = h.label;
        btn.appendChild(dot);
        btn.appendChild(lbl);

        btn.addEventListener('click', (ev) => {
          ev.stopPropagation();
          selectHotspot(h.id, true);
        });
        mv.appendChild(btn);
      }
    }

    function updateHotspotBoundingPositions() {
      if (!mv || typeof mv.getDimensions !== 'function') return;
      try {
        const size = mv.getDimensions();
        const center = mv.getBoundingBoxCenter();
        for (const h of HOTSPOTS_DATA) {
          const px = center.x + h.rx * size.x;
          const py = center.y + h.ry * size.y;
          const pz = center.z + h.rz * size.z;
          worldPositions[h.id] = { x: px, y: py, z: pz };
          mv.updateHotspot({
            name: 'hotspot-' + h.id,
            position: px.toFixed(4) + 'm ' + py.toFixed(4) + 'm ' + pz.toFixed(4) + 'm',
            normal: h.nx + 'm ' + h.ny + 'm ' + h.nz + 'm'
          });
        }
      } catch (_) {}
    }

    function setActiveHotspotClass(activeId) {
      const buttons = mv.querySelectorAll('button.hotspot');
      buttons.forEach((btn) => {
        if (activeId && btn.dataset.hotspotId === activeId) {
          btn.classList.add('active');
        } else {
          btn.classList.remove('active');
        }
      });
    }

    function selectHotspot(id, notifyFlutter) {
      const item = HOTSPOTS_DATA.find((h) => h.id === id);
      if (!item) return;
      setActiveHotspotClass(id);
      mv.removeAttribute('auto-rotate');

      const wp = worldPositions[id];
      if (wp) {
        mv.cameraTarget = wp.x.toFixed(4) + 'm ' + wp.y.toFixed(4) + 'm ' + wp.z.toFixed(4) + 'm';
      }
      if (item.orbit) {
        mv.cameraOrbit = item.orbit;
      }
      if (notifyFlutter) {
        postBridge('hotspot:' + id);
      }
    }

    window.focusHotspotById = function(id) {
      if (!isModelReady) return;
      selectHotspot(id, false);
    };

    window.resetCameraView = function() {
      setActiveHotspotClass(null);
      if (!mv) return;
      mv.cameraTarget = 'auto auto auto';
      mv.cameraOrbit = 'auto auto auto';
      mv.setAttribute('auto-rotate', '');
    };

    window.addEventListener('message', (event) => {
      const data = event.data;
      if (!data || data.channel !== CHANNEL_ID) return;
      if (data.cmd === 'focus' && data.id) {
        window.focusHotspotById(data.id);
      } else if (data.cmd === 'reset') {
        window.resetCameraView();
      } else if (data.cmd === 'autoRotate' && mv) {
        if (data.active) mv.setAttribute('auto-rotate', '');
        else mv.removeAttribute('auto-rotate');
      } else if (data.cmd === 'dispose') {
        disposeViewer();
      }
    });

    buildHotspotButtons();

    let downX = 0, downY = 0, downTime = 0;
    if (mv) {
      mv.addEventListener('pointerdown', (e) => {
        downX = e.clientX;
        downY = e.clientY;
        downTime = Date.now();
      });

      mv.addEventListener('pointerup', (e) => {
        if (!isModelReady || HOTSPOTS_DATA.length === 0) return;
        if (e.target && e.target.closest && e.target.closest('button.hotspot')) {
          return;
        }
        const distPx = Math.hypot(e.clientX - downX, e.clientY - downY);
        const elapsedMs = Date.now() - downTime;
        if (distPx > 9 || elapsedMs > 320) return;

        if (typeof mv.positionAndNormalFromPoint === 'function') {
          try {
            const hit = mv.positionAndNormalFromPoint(e.clientX, e.clientY);
            if (hit && hit.position) {
              let bestId = null;
              let bestDist = Infinity;
              for (const h of HOTSPOTS_DATA) {
                const wp = worldPositions[h.id];
                if (!wp) continue;
                const d = Math.hypot(
                  hit.position.x - wp.x,
                  hit.position.y - wp.y,
                  hit.position.z - wp.z
                );
                if (d < bestDist) {
                  bestDist = d;
                  bestId = h.id;
                }
              }
              if (bestId) {
                selectHotspot(bestId, true);
              }
            }
          } catch (_) {}
        }
      });

      mv.addEventListener('progress', (event) => {
        if (event.detail && typeof event.detail.totalProgress === 'number') {
          const pct = Math.round(event.detail.totalProgress * 100);
          postBridge('progress:' + pct);
        }
      });

      mv.addEventListener('load', () => {
        isModelReady = true;
        updateHotspotBoundingPositions();
        revokeActiveObjectUrl();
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
      // Di mobile browser, hindari menggandakan file GLB ke IndexedDB Blob di RAM JS
      // (biarkan HTTP cache browser bekerja agar tidak memicu OOM reload tab HP).
      if (IS_MOBILE_WEB) {
        mv.src = MODEL_URL;
        return;
      }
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
          revokeActiveObjectUrl();
          activeObjectUrl = URL.createObjectURL(cachedBlob);
          mv.src = activeObjectUrl;
          return;
        }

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
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (kIsWeb) {
      return WebHtmlIframe(
        htmlContent: _webHtmlCache,
        channelId: _channelId,
        selectedId: widget.selectedHotspotId,
        autoRotate: widget.isActive && widget.selectedHotspotId == null,
        onMessage: _handleBridgeMessage,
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
