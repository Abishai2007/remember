import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebFrame extends StatelessWidget {
  final String url;
  final controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted);

  WebFrame(this.url, {super.key});

  @override
  Widget build(BuildContext context) {
    return WebViewWidget(
        controller: controller..loadRequest(Uri.parse(url)));
  }
}
