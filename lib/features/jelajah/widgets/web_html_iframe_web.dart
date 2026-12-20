import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';

@JS('document')
external JSObject get _document;

@JS('window')
external JSObject get _window;

class WebHtmlIframe extends StatefulWidget {
  final String htmlContent;
  final String channelId;
  final String? selectedId;
  final bool autoRotate;
  final ValueChanged<String>? onMessage;

  const WebHtmlIframe({
    super.key,
    required this.htmlContent,
    required this.channelId,
    this.selectedId,
    this.autoRotate = true,
    this.onMessage,
  });

  @override
  State<WebHtmlIframe> createState() => _WebHtmlIframeState();
}

class _WebHtmlIframeState extends State<WebHtmlIframe> {
  static int _viewSeq = 0;

  late final String _viewType;
  late final JSFunction _messageListener;
  JSObject? _iframeElement;

  @override
  void initState() {
    super.initState();
    _viewType = 'lakon-3d-iframe-${_viewSeq++}';

    _messageListener = ((JSObject event) {
      if (!mounted) return;
      final iframeWin = _iframeElement?.getProperty<JSAny?>('contentWindow'.toJS);
      final eventSource = event.getProperty<JSAny?>('source'.toJS);
      if (iframeWin == null || eventSource != iframeWin) return;

      final rawData = event.getProperty<JSAny?>('data'.toJS);
      if (rawData == null || !rawData.isA<JSObject>()) return;
      final data = rawData as JSObject;
      final channel = data.getProperty<JSAny?>('channel'.toJS);
      if (channel == null || !channel.isA<JSString>()) return;
      if ((channel as JSString).toDart != widget.channelId) return;

      final msg = data.getProperty<JSAny?>('message'.toJS);
      if (msg != null && msg.isA<JSString>()) {
        widget.onMessage?.call((msg as JSString).toDart);
      }
    }).toJS;

    _window.callMethod<JSAny?>(
      'addEventListener'.toJS,
      'message'.toJS,
      _messageListener,
    );

    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int _) {
      final iframe = _document.callMethod<JSObject>(
        'createElement'.toJS,
        'iframe'.toJS,
      );
      final style = iframe.getProperty<JSObject>('style'.toJS);
      style.setProperty('border'.toJS, 'none'.toJS);
      style.setProperty('width'.toJS, '100%'.toJS);
      style.setProperty('height'.toJS, '100%'.toJS);
      style.setProperty('background'.toJS, 'transparent'.toJS);
      style.setProperty('overscrollBehavior'.toJS, 'none'.toJS);
      iframe.setProperty('allow'.toJS, 'autoplay; fullscreen'.toJS);
      iframe.setProperty(
        'sandbox'.toJS,
        'allow-scripts allow-same-origin'.toJS,
      );
      iframe.setProperty('srcdoc'.toJS, widget.htmlContent.toJS);
      _iframeElement = iframe;
      return iframe;
    });
  }

  @override
  void didUpdateWidget(covariant WebHtmlIframe oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.htmlContent != widget.htmlContent) {
      _iframeElement?.setProperty('srcdoc'.toJS, widget.htmlContent.toJS);
      return;
    }
    if (oldWidget.selectedId != widget.selectedId) {
      if (widget.selectedId != null && widget.selectedId!.isNotEmpty) {
        _postCommand({'cmd': 'focus', 'id': widget.selectedId!});
      } else {
        _postCommand({'cmd': 'reset'});
      }
    }
    if (oldWidget.autoRotate != widget.autoRotate) {
      _postCommand({'cmd': 'autoRotate', 'active': widget.autoRotate});
    }
  }

  void _postCommand(Map<String, Object> fields) {
    final winAny = _iframeElement?.getProperty<JSAny?>('contentWindow'.toJS);
    if (winAny == null || !winAny.isA<JSObject>()) return;

    final obj = JSObject();
    obj.setProperty('channel'.toJS, widget.channelId.toJS);
    fields.forEach((key, value) {
      if (value is String) {
        obj.setProperty(key.toJS, value.toJS);
      } else if (value is bool) {
        obj.setProperty(key.toJS, value.toJS);
      }
    });

    (winAny as JSObject).callMethod<JSAny?>(
      'postMessage'.toJS,
      obj,
      '*'.toJS,
    );
  }

  @override
  void dispose() {
    _window.callMethod<JSAny?>(
      'removeEventListener'.toJS,
      'message'.toJS,
      _messageListener,
    );
    // Segera lepas konteks WebGL & memori iframe saat keluar dari layar 3D
    // agar browser HP (Chrome Android / Safari iOS) tidak OOM & auto-reload tab.
    try {
      _postCommand({'cmd': 'dispose'});
      _iframeElement?.setProperty('srcdoc'.toJS, ''.toJS);
      _iframeElement?.setProperty('src'.toJS, 'about:blank'.toJS);
      _iframeElement?.callMethod<JSAny?>('remove'.toJS);
    } catch (_) {}
    _iframeElement = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(viewType: _viewType);
  }
}
