import 'package:flutter/widgets.dart';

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
  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
