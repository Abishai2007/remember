import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

final kIsWebKit = false;

class WebFrame extends StatelessWidget {
  final String url;

  const WebFrame(this.url, {super.key});

  @override
  Widget build(BuildContext context) {
    return WebViewWidget(
      controller: WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..loadRequest(Uri.parse(url)),
      gestureRecognizers: {Factory(() => EagerGestureRecognizer())},
    );
  }
}
