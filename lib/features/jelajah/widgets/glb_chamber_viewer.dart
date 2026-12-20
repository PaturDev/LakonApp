import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../../../models/candi_3d_data.dart';
import 'web_html_iframe.dart';

/// Viewer 3D ruang Bilik Dalam berbasis Three.js yang menampilkan seluruh arca
/// dalam satu ruang altar batu andesit (kiri, tengah di singgasana, kanan),
/// berjalan di Android/iOS (WebView) dan Flutter Web (iframe).
class GlbChamberViewer extends StatefulWidget {
  final List<Candi3DArca> arcas;
  final String? selectedArcaId;
  final ValueChanged<int>? onProgress;
  final VoidCallback? onLoaded;
  final ValueChanged<String>? onError;
  final ValueChanged<String>? onArcaSelected;

  const GlbChamberViewer({
    super.key,
    required this.arcas,
    this.selectedArcaId,
    this.onProgress,
    this.onLoaded,
    this.onError,
    this.onArcaSelected,
  });

  @override
  State<GlbChamberViewer> createState() => _GlbChamberViewerState();
}

class _GlbChamberViewerState extends State<GlbChamberViewer> {
  static int _channelSeq = 0;

  late final String _channelId;
  WebViewController? _controller;
  bool _isSceneReady = false;
  String _loadedSignature = '';
  String _webHtmlCache = '';

  String get _signature =>
      widget.arcas.map((a) => '${a.id}:${a.modelUrl}').join('|');

  @override
  void initState() {
    super.initState();
    _channelId = 'chamber_${_channelSeq++}';
    _loadedSignature = _signature;
    if (kIsWeb) {
      _webHtmlCache = _buildChamberHtml(_channelId);
    } else {
      _initChamberController();
    }
  }

  @override
  void didUpdateWidget(covariant GlbChamberViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_loadedSignature != _signature) {
      _loadedSignature = _signature;
      if (kIsWeb) {
        _isSceneReady = false;
        _webHtmlCache = _buildChamberHtml(_channelId);
      } else {
        _initChamberController();
      }
      return;
    }

    if (!kIsWeb &&
        oldWidget.selectedArcaId != widget.selectedArcaId &&
        _isSceneReady) {
      _applySelectionMobile(widget.selectedArcaId);
    }
  }

  void _handleBridgeMessage(String msg) {
    if (!mounted) return;
    if (msg == 'loaded') {
      _isSceneReady = true;
      widget.onProgress?.call(100);
      widget.onLoaded?.call();
      if (!kIsWeb && widget.selectedArcaId != null) {
        _applySelectionMobile(widget.selectedArcaId);
      }
    } else if (msg.startsWith('progress:')) {
      final pct = int.tryParse(msg.substring('progress:'.length)) ?? 0;
      widget.onProgress?.call(pct);
    } else if (msg.startsWith('arca:')) {
      final id = msg.substring('arca:'.length);
      widget.onArcaSelected?.call(id);
    } else if (msg.startsWith('error:')) {
      widget.onError?.call(msg.substring('error:'.length));
    }
  }

  void _applySelectionMobile(String? arcaId) {
    if (_controller == null) return;
    if (arcaId == null || arcaId.isEmpty) {
      _controller!.runJavaScript(
        'if (window.resetChamberCamera) { window.resetChamberCamera(); }',
      );
    } else {
      final safeId = jsonEncode(arcaId);
      _controller!.runJavaScript(
        'if (window.focusArcaById) { window.focusArcaById($safeId); }',
      );
    }
  }

  void _initChamberController() {
    _isSceneReady = false;

    final controller = _controller ??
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
            'ChamberBridge',
            onMessageReceived: (JavaScriptMessage message) {
              _handleBridgeMessage(message.message);
            },
          ));

    if (!kIsWeb && controller.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(kDebugMode);
    }

    _controller = controller;
    controller.loadHtmlString(
      _buildChamberHtml(_channelId),
      baseUrl: 'https://oxfzvwebbbemmvrmmuxj.supabase.co/',
    );
  }

  String _buildChamberHtml(String channelId) {
    final channelJson = jsonEncode(channelId);
    final arcasJson =
        jsonEncode(widget.arcas.map((a) => a.toChamberJson()).toList());
    final initialSelectedJson = jsonEncode(widget.selectedArcaId ?? '');

    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <script type="importmap">
    {
      "imports": {
        "three": "https://cdn.jsdelivr.net/npm/three@0.160.0/build/three.module.js",
        "three/addons/": "https://cdn.jsdelivr.net/npm/three@0.160.0/examples/jsm/"
      }
    }
  </script>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    html, body {
      width: 100%;
      height: 100%;
      overflow: hidden;
      overscroll-behavior: none;
      background: radial-gradient(circle at 50% 42%, #3a3128 0%, #241e19 72%, #191511 100%);
      touch-action: none;
      user-select: none;
      -webkit-user-select: none;
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
    }
    #canvas-host {
      position: fixed;
      inset: 0;
    }
    #labels {
      position: fixed;
      inset: 0;
      pointer-events: none;
      overflow: hidden;
    }
    .pin {
      position: absolute;
      transform: translate(-50%, -100%);
      display: inline-flex;
      align-items: center;
      gap: 6px;
      min-height: 28px;
      padding: 5px 11px 5px 8px;
      border-radius: 999px;
      border: 1.5px solid rgba(232, 200, 104, 0.94);
      background: rgba(24, 20, 16, 0.90);
      color: #F6F2EA;
      font-size: 11.5px;
      font-weight: 600;
      white-space: nowrap;
      box-shadow: 0 4px 12px rgba(0, 0, 0, 0.45);
      pointer-events: auto;
      cursor: pointer;
      transition: transform 0.16s ease, background 0.16s ease, opacity 0.16s ease;
    }
    @keyframes arcaPulse {
      0%, 100% { box-shadow: 0 0 0 3px rgba(232, 200, 104, 0.24); }
      50% { box-shadow: 0 0 0 6px rgba(232, 200, 104, 0.52); }
    }
    .pin .dot {
      width: 8px;
      height: 8px;
      border-radius: 50%;
      background: #E8C868;
      box-shadow: 0 0 0 3px rgba(232, 200, 104, 0.30);
      animation: arcaPulse 2.1s ease-in-out infinite;
      flex-shrink: 0;
    }
    .pin .sub {
      display: none;
      font-size: 9px;
      font-weight: 600;
      opacity: 0.85;
      margin-left: 2px;
    }
    .pin.active {
      background: #E8C868;
      color: #1F1A14;
      border-color: #FFF4D4;
      transform: translate(-50%, -100%) scale(1.06);
      z-index: 10;
    }
    .pin.active .dot {
      background: #1F1A14;
      box-shadow: none;
    }
    .pin.active .sub {
      display: inline;
    }
  </style>
</head>
<body>
  <div id="canvas-host"></div>
  <div id="labels"></div>

  <script type="module">
    import * as THREE from 'three';
    import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
    import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
    import { DRACOLoader } from 'three/addons/loaders/DRACOLoader.js';

    const CHANNEL_ID = $channelJson;
    const ARCAS = $arcasJson;
    const INITIAL_SELECTED_ID = $initialSelectedJson;
    const DB_NAME = "Lakon3DCacheDB";
    const STORE_NAME = "models";
    const IS_NATIVE_WEBVIEW = Boolean(window.ChamberBridge && typeof window.ChamberBridge.postMessage === 'function');
    const IS_MOBILE = /Mobi|Android|iPhone|iPad|iPod/i.test(navigator.userAgent) || window.innerWidth < 768;
    const IS_MOBILE_WEB = !IS_NATIVE_WEBVIEW && IS_MOBILE;
    let isDisposed = false;
    let rafId = 0;

    function postBridge(msg) {
      if (window.ChamberBridge && typeof window.ChamberBridge.postMessage === 'function') {
        window.ChamberBridge.postMessage(msg);
      } else if (window.parent && window.parent !== window) {
        window.parent.postMessage({ channel: CHANNEL_ID, message: msg }, '*');
      }
    }

    const host = document.getElementById('canvas-host');
    const labelsLayer = document.getElementById('labels');

    // Hitung ukuran ruang bilik secara adaptif (mendukung 1, 3, hingga 7 arca)
    const xs = ARCAS.map((a) => a.posX || 0);
    const zs = ARCAS.map((a) => a.posZ || 0);
    const minX = xs.length ? Math.min(...xs) : 0;
    const maxX = xs.length ? Math.max(...xs) : 0;
    const minZ = zs.length ? Math.min(...zs) : 0;
    const maxZ = zs.length ? Math.max(...zs) : 0;
    const spanX = Math.max(maxX - minX, 0);
    const spanZ = Math.max(maxZ - minZ, 0);
    const centerX = (minX + maxX) * 0.5;
    const centerZ = (minZ + maxZ) * 0.5;
    const isSingle = ARCAS.length <= 1;
    const isGrand = ARCAS.length >= 5;

    const scene = new THREE.Scene();
    scene.fog = new THREE.FogExp2(0x231d18, isGrand ? 0.022 : 0.038);

    const camera = new THREE.PerspectiveCamera(42, window.innerWidth / Math.max(window.innerHeight, 1), 0.1, 80);

    function computeDefaultCamZ() {
      const aspect = Math.max(window.innerWidth / Math.max(window.innerHeight, 1), 0.35);
      const vHalfRad = THREE.MathUtils.degToRad(camera.fov * 0.5);
      const hHalfTan = Math.tan(vHalfRad) * aspect;
      if (isSingle) {
        return THREE.MathUtils.clamp(1.55 / hHalfTan, 4.3, 6.2);
      }
      const neededHalfWidth = Math.max(2.65, spanX * 0.5 + 1.25);
      const baseZ = neededHalfWidth / hHalfTan;
      return isGrand
          ? THREE.MathUtils.clamp(baseZ + maxZ * 0.55, 8.6, 15.8)
          : THREE.MathUtils.clamp(baseZ, 6.2, 11.5);
    }

    const DEFAULT_TARGET = new THREE.Vector3(centerX, isSingle ? 1.48 : 1.32, centerZ);
    function getDefaultCamPos() {
      const camY = isGrand ? 4.35 : (isSingle ? 2.05 : 2.25);
      return new THREE.Vector3(centerX, camY, centerZ + computeDefaultCamZ());
    }
    camera.position.copy(getDefaultCamPos());

    const renderer = new THREE.WebGLRenderer({
      antialias: !IS_MOBILE,
      alpha: true,
      powerPreference: IS_MOBILE ? 'default' : 'high-performance'
    });
    renderer.setPixelRatio(IS_MOBILE ? Math.min(window.devicePixelRatio || 1, 1.25) : Math.min(window.devicePixelRatio || 1, 2));
    renderer.setSize(window.innerWidth, window.innerHeight);
    renderer.outputColorSpace = THREE.SRGBColorSpace;
    renderer.toneMapping = THREE.ACESFilmicToneMapping;
    renderer.toneMappingExposure = 1.08;
    renderer.shadowMap.enabled = !IS_MOBILE;
    if (!IS_MOBILE) {
      renderer.shadowMap.type = THREE.PCFSoftShadowMap;
    }
    host.appendChild(renderer.domElement);

    const controls = new OrbitControls(camera, renderer.domElement);
    controls.enableDamping = true;
    controls.dampingFactor = 0.07;
    controls.target.copy(DEFAULT_TARGET);
    controls.minDistance = 2.0;
    controls.maxDistance = Math.max(14.5, computeDefaultCamZ() * 1.65);
    controls.maxPolarAngle = Math.PI * 0.49;
    controls.minPolarAngle = 0.20;

    // Pencahayaan hangat ruang bilik candi
    const hemi = new THREE.HemisphereLight(0xffe7c2, 0x3b2f24, 1.2);
    scene.add(hemi);

    const shadowSpan = Math.max(5.5, spanX * 0.75 + 3.0);
    const keyLight = new THREE.DirectionalLight(0xfff0d4, 2.15);
    keyLight.position.set(3.6, 8.2, 5.8);
    keyLight.castShadow = !IS_MOBILE;
    if (!IS_MOBILE) {
      keyLight.shadow.mapSize.set(1024, 1024);
      keyLight.shadow.camera.near = 1;
      keyLight.shadow.camera.far = 28;
      keyLight.shadow.camera.left = -shadowSpan;
      keyLight.shadow.camera.right = shadowSpan;
      keyLight.shadow.camera.top = shadowSpan;
      keyLight.shadow.camera.bottom = -shadowSpan;
    }
    scene.add(keyLight);

    const rimLight = new THREE.DirectionalLight(0xe5b94e, 0.9);
    rimLight.position.set(-4.5, 4.8, -4.5);
    scene.add(rimLight);

    const shrinePoint = new THREE.PointLight(0xffb95a, 1.4, isGrand ? 18 : 11, 1.5);
    shrinePoint.position.set(centerX, isGrand ? 4.4 : 3.3, centerZ + 1.8);
    scene.add(shrinePoint);

    // Lingkungan Altar Bilik Dalam adaptif
    const chamberGroup = new THREE.Group();
    const stoneDarkMat = new THREE.MeshStandardMaterial({ color: 0x383028, roughness: 0.92, metalness: 0.05 });
    const stoneMidMat = new THREE.MeshStandardMaterial({ color: 0x4b4035, roughness: 0.88, metalness: 0.06 });
    const stoneTrimMat = new THREE.MeshStandardMaterial({ color: 0x625344, roughness: 0.84, metalness: 0.08 });

    const floorW = isSingle ? 3.8 : Math.max(6.6, spanX + 3.4);
    const floorD = isSingle ? 3.6 : Math.max(4.4, spanZ + 3.4);
    const floorMesh = new THREE.Mesh(new THREE.BoxGeometry(floorW, 0.28, floorD), stoneDarkMat);
    floorMesh.position.set(centerX, -0.14, centerZ);
    floorMesh.receiveShadow = true;
    chamberGroup.add(floorMesh);

    const floorStep = new THREE.Mesh(new THREE.BoxGeometry(floorW - 0.7, 0.1, floorD - 0.7), stoneMidMat);
    floorStep.position.set(centerX, 0.05, centerZ);
    floorStep.receiveShadow = true;
    chamberGroup.add(floorStep);

    const backZ = minZ - (isSingle ? 1.35 : 1.45);
    const backWall = new THREE.Mesh(new THREE.BoxGeometry(floorW - 0.7, 1.35, 0.26), stoneDarkMat);
    backWall.position.set(centerX, 0.72, backZ);
    backWall.receiveShadow = true;
    chamberGroup.add(backWall);

    const backCornice = new THREE.Mesh(new THREE.BoxGeometry(floorW - 0.45, 0.14, 0.36), stoneTrimMat);
    backCornice.position.set(centerX, 1.44, backZ);
    chamberGroup.add(backCornice);

    const arcaMeta = {};
    const clickableMeshes = [];
    const pinElements = {};

    for (const a of ARCAS) {
      const isMainCenter = a.pedestalHeight >= 0.36;
      const pedW = isMainCenter ? 1.55 : 1.18;
      const pedD = isMainCenter ? 1.45 : 1.15;
      const ped = new THREE.Mesh(new THREE.BoxGeometry(pedW, a.pedestalHeight, pedD), stoneMidMat);
      ped.position.set(a.posX, a.pedestalHeight / 2, a.posZ);
      ped.receiveShadow = true;
      ped.castShadow = true;
      chamberGroup.add(ped);

      const trim = new THREE.Mesh(new THREE.BoxGeometry(pedW + 0.12, 0.06, pedD + 0.12), stoneTrimMat);
      trim.position.set(a.posX, a.pedestalHeight - 0.02, a.posZ);
      chamberGroup.add(trim);

      const ringGeo = new THREE.RingGeometry(pedW * 0.48, pedW * 0.56, 40);
      const ringMat = new THREE.MeshBasicMaterial({
        color: 0xe8c868,
        side: THREE.DoubleSide,
        transparent: true,
        opacity: 0.34
      });
      const ring = new THREE.Mesh(ringGeo, ringMat);
      ring.rotation.x = -Math.PI / 2;
      ring.position.set(a.posX, a.pedestalHeight + 0.015, a.posZ);
      chamberGroup.add(ring);

      const anchorTop = new THREE.Vector3(a.posX, a.pedestalHeight + a.targetHeight + 0.22, a.posZ);
      const focusCenter = new THREE.Vector3(a.posX, a.pedestalHeight + a.targetHeight * 0.52, a.posZ);
      arcaMeta[a.id] = { config: a, ring, anchorTop, focusCenter };

      const pin = document.createElement('button');
      pin.type = 'button';
      pin.className = 'pin';
      pin.dataset.arcaId = a.id;
      const dot = document.createElement('span');
      dot.className = 'dot';
      const txt = document.createElement('span');
      txt.textContent = a.shortLabel || a.name;
      pin.appendChild(dot);
      pin.appendChild(txt);
      if (a.positionLabel) {
        const sub = document.createElement('span');
        sub.className = 'sub';
        sub.textContent = '· ' + a.positionLabel;
        pin.appendChild(sub);
      }
      pin.addEventListener('click', (ev) => {
        ev.stopPropagation();
        selectArca(a.id, true);
      });
      labelsLayer.appendChild(pin);
      pinElements[a.id] = pin;
    }

    scene.add(chamberGroup);

    let tween = null;
    controls.addEventListener('start', () => {
      tween = null;
    });

    function animateCameraTo(targetPos, targetLookAt) {
      tween = {
        startPos: camera.position.clone(),
        endPos: targetPos.clone(),
        startLook: controls.target.clone(),
        endLook: targetLookAt.clone(),
        t: 0
      };
    }

    function updatePinHighlight(activeId) {
      for (const a of ARCAS) {
        const pin = pinElements[a.id];
        const meta = arcaMeta[a.id];
        const isActive = activeId && a.id === activeId;
        if (pin) {
          pin.classList.toggle('active', Boolean(isActive));
        }
        if (meta && meta.ring) {
          meta.ring.material.opacity = isActive ? 0.88 : 0.34;
        }
      }
    }

    function selectArca(id, notifyFlutter) {
      const meta = arcaMeta[id];
      if (!meta) return;
      updatePinHighlight(id);
      const look = meta.focusCenter;
      const isMain = meta.config.pedestalHeight >= 0.36;
      const dist = isMain ? 3.55 : 3.15;
      // Untuk arca di baris belakang (mis. Ganesha) atau menghadap terbalik (Lembu Nandi),
      // arahkan kamera sedikit dari atas agar pandangan selalu bebas halangan.
      const isBackRow = (meta.config.posZ || 0) < -1.2;
      const elevateY = isBackRow ? 0.95 : 0.42;
      const sideX = (meta.config.posX || 0) * 0.14 + (isBackRow && meta.config.posX === 0 ? 1.15 : 0);
      const camOffset = new THREE.Vector3(sideX, elevateY, dist);
      animateCameraTo(look.clone().add(camOffset), look);
      if (notifyFlutter) {
        postBridge('arca:' + id);
      }
    }

    window.focusArcaById = function(id) {
      selectArca(id, false);
    };

    window.resetChamberCamera = function() {
      updatePinHighlight(null);
      animateCameraTo(getDefaultCamPos(), DEFAULT_TARGET);
    };

    window.addEventListener('message', (event) => {
      const data = event.data;
      if (!data || data.channel !== CHANNEL_ID) return;
      if (data.cmd === 'focus' && data.id) {
        window.focusArcaById(data.id);
      } else if (data.cmd === 'reset') {
        window.resetChamberCamera();
      } else if (data.cmd === 'dispose') {
        disposeChamber();
      }
    });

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

    async function fetchWithCache(url, onPct) {
      if (!IS_MOBILE_WEB) {
        try {
          const db = await openCacheDB();
          const cached = await new Promise((resolve) => {
            const tx = db.transaction(STORE_NAME, 'readonly');
            const req = tx.objectStore(STORE_NAME).get(url);
            req.onsuccess = () => resolve(req.result || null);
            req.onerror = () => resolve(null);
          });
          if (cached && cached.size > 1024) {
            onPct(100);
            return await cached.arrayBuffer();
          }
        } catch (_) {}
      }

      const response = await fetch(url, { mode: 'cors' });
      if (!response.ok) {
        throw new Error('HTTP ' + response.status);
      }
      if (IS_MOBILE_WEB) {
        const buf = await response.arrayBuffer();
        onPct(100);
        return buf;
      }
      const total = Number(response.headers.get('content-length') || 0);
      const reader = response.body ? response.body.getReader() : null;
      if (!reader) {
        const buf = await response.arrayBuffer();
        onPct(100);
        return buf;
      }

      const chunks = [];
      let received = 0;
      while (true) {
        const { done, value } = await reader.read();
        if (done) break;
        chunks.push(value);
        received += value.length;
        if (total > 0) {
          onPct(Math.min(99, Math.round((received / total) * 100)));
        }
      }
      onPct(100);
      const blob = new Blob(chunks, { type: 'model/gltf-binary' });
      try {
        const db = await openCacheDB();
        const tx = db.transaction(STORE_NAME, 'readwrite');
        tx.objectStore(STORE_NAME).put(blob, url);
      } catch (_) {}
      return await blob.arrayBuffer();
    }

    const loader = new GLTFLoader();
    const dracoLoader = new DRACOLoader();
    dracoLoader.setDecoderPath('https://www.gstatic.com/draco/versioned/decoders/1.5.7/');
    loader.setDRACOLoader(dracoLoader);

    const progressByUrl = {};
    for (const a of ARCAS) progressByUrl[a.id] = 0;

    function emitCombinedProgress() {
      const vals = Object.values(progressByUrl);
      const avg = vals.length ? Math.round(vals.reduce((s, v) => s + v, 0) / vals.length) : 100;
      postBridge('progress:' + Math.min(99, avg));
    }

    async function loadSingleArca(a) {
      const buffer = await fetchWithCache(a.modelUrl, (pct) => {
        progressByUrl[a.id] = pct;
        emitCombinedProgress();
      });

      const gltf = await new Promise((resolve, reject) => {
        loader.parse(buffer, '', resolve, reject);
      });

      const model = gltf.scene;
      const box = new THREE.Box3().setFromObject(model);
      const size = new THREE.Vector3();
      box.getSize(size);
      const maxDim = Math.max(size.y, 0.001);
      const scaleFactor = a.targetHeight / maxDim;
      model.scale.setScalar(scaleFactor);
      model.rotation.y = a.rotY || 0;

      model.updateMatrixWorld(true);
      const scaledBox = new THREE.Box3().setFromObject(model);
      const scaledCenter = new THREE.Vector3();
      scaledBox.getCenter(scaledCenter);

      model.position.x += (a.posX - scaledCenter.x);
      model.position.z += (a.posZ - scaledCenter.z);
      model.position.y += (a.pedestalHeight - scaledBox.min.y);

      model.traverse((obj) => {
        if (obj.isMesh) {
          obj.castShadow = !IS_MOBILE;
          obj.receiveShadow = !IS_MOBILE;
          obj.userData.arcaId = a.id;
          clickableMeshes.push(obj);
        }
      });

      scene.add(model);

      const finalBox = new THREE.Box3().setFromObject(model);
      const finalCenter = new THREE.Vector3();
      finalBox.getCenter(finalCenter);
      arcaMeta[a.id].focusCenter.copy(finalCenter);
      arcaMeta[a.id].anchorTop.set(finalCenter.x, finalBox.max.y + 0.20, finalCenter.z);
      return true;
    }

    async function initModels() {
      let successCount = 0;
      if (IS_MOBILE) {
        // Di HP, muat arca satu per satu agar lonjakan RAM decode GLB tidak memicu crash/reload browser.
        for (const a of ARCAS) {
          if (isDisposed) return;
          try {
            await loadSingleArca(a);
            successCount++;
          } catch (_) {}
        }
      } else {
        const results = await Promise.allSettled(ARCAS.map((a) => loadSingleArca(a)));
        successCount = results.filter((r) => r.status === 'fulfilled').length;
      }
      if (isDisposed) return;
      if (successCount > 0) {
        if (INITIAL_SELECTED_ID && arcaMeta[INITIAL_SELECTED_ID]) {
          selectArca(INITIAL_SELECTED_ID, false);
        }
        postBridge('loaded');
      } else {
        postBridge('error:Gagal memuat model arca 3D');
      }
    }

    initModels();

    const raycaster = new THREE.Raycaster();
    const pointerNdc = new THREE.Vector2();
    let downX = 0, downY = 0, downTime = 0;

    renderer.domElement.addEventListener('pointerdown', (e) => {
      downX = e.clientX;
      downY = e.clientY;
      downTime = Date.now();
    });

    renderer.domElement.addEventListener('pointerup', (e) => {
      const distPx = Math.hypot(e.clientX - downX, e.clientY - downY);
      const elapsed = Date.now() - downTime;
      if (distPx > 9 || elapsed > 320 || clickableMeshes.length === 0) return;

      const rect = renderer.domElement.getBoundingClientRect();
      pointerNdc.x = ((e.clientX - rect.left) / rect.width) * 2 - 1;
      pointerNdc.y = -((e.clientY - rect.top) / rect.height) * 2 + 1;

      raycaster.setFromCamera(pointerNdc, camera);
      const hits = raycaster.intersectObjects(clickableMeshes, false);
      if (hits.length > 0) {
        const hitId = hits[0].object.userData.arcaId;
        if (hitId) {
          selectArca(hitId, true);
        }
      }
    });

    function projectPins() {
      const width = window.innerWidth;
      const height = window.innerHeight;
      const v = new THREE.Vector3();
      for (const a of ARCAS) {
        const pin = pinElements[a.id];
        const meta = arcaMeta[a.id];
        if (!pin || !meta) continue;
        v.copy(meta.anchorTop).project(camera);
        if (v.z > 1 || v.z < -1) {
          pin.style.opacity = '0';
          continue;
        }
        const x = (v.x * 0.5 + 0.5) * width;
        const y = (-v.y * 0.5 + 0.5) * height;
        pin.style.left = x.toFixed(1) + 'px';
        pin.style.top = y.toFixed(1) + 'px';
        pin.style.opacity = '1';
      }
    }

    window.addEventListener('resize', () => {
      camera.aspect = window.innerWidth / Math.max(window.innerHeight, 1);
      camera.updateProjectionMatrix();
      renderer.setSize(window.innerWidth, window.innerHeight);
    });

    function disposeMaterial(mat) {
      if (!mat) return;
      for (const key of ['map', 'normalMap', 'roughnessMap', 'metalnessMap', 'aoMap', 'emissiveMap', 'alphaMap']) {
        if (mat[key] && typeof mat[key].dispose === 'function') {
          mat[key].dispose();
        }
      }
      if (typeof mat.dispose === 'function') {
        mat.dispose();
      }
    }

    function disposeChamber() {
      if (isDisposed) return;
      isDisposed = true;
      if (rafId) cancelAnimationFrame(rafId);
      try { dracoLoader.dispose(); } catch (_) {}
      try {
        scene.traverse((obj) => {
          if (obj.geometry && typeof obj.geometry.dispose === 'function') {
            obj.geometry.dispose();
          }
          if (obj.material) {
            if (Array.isArray(obj.material)) {
              obj.material.forEach(disposeMaterial);
            } else {
              disposeMaterial(obj.material);
            }
          }
        });
      } catch (_) {}
      try { controls.dispose(); } catch (_) {}
      try { renderer.renderLists.dispose(); } catch (_) {}
      try { renderer.dispose(); } catch (_) {}
      try { renderer.forceContextLoss(); } catch (_) {}
    }
    window.addEventListener('pagehide', disposeChamber);
    window.addEventListener('beforeunload', disposeChamber);

    function animate() {
      if (isDisposed) return;
      rafId = requestAnimationFrame(animate);
      if (document.hidden) return;
      if (tween) {
        tween.t = Math.min(1, tween.t + 0.055);
        const ease = tween.t < 0.5
            ? 4 * tween.t * tween.t * tween.t
            : 1 - Math.pow(-2 * tween.t + 2, 3) / 2;
        camera.position.lerpVectors(tween.startPos, tween.endPos, ease);
        controls.target.lerpVectors(tween.startLook, tween.endLook, ease);
        if (tween.t >= 1) tween = null;
      }
      controls.update();
      projectPins();
      renderer.render(scene, camera);
    }
    animate();
  </script>
</body>
</html>
''';
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return WebHtmlIframe(
        htmlContent: _webHtmlCache,
        channelId: _channelId,
        selectedId: widget.selectedArcaId,
        onMessage: _handleBridgeMessage,
      );
    }

    final controller = _controller;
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
