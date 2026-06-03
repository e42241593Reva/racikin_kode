import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class MidtransSnapScreen extends StatefulWidget {
  final String snapToken;
  final VoidCallback onSuccess;
  final VoidCallback onPending;
  final VoidCallback onError;

  const MidtransSnapScreen({
    super.key,
    required this.snapToken,
    required this.onSuccess,
    required this.onPending,
    required this.onError,
  });

  @override
  State<MidtransSnapScreen> createState() => _MidtransSnapScreenState();
}

class _MidtransSnapScreenState extends State<MidtransSnapScreen> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onUrlChange: (change) {
          final url = change.url ?? '';
          if (url.contains('transaction_status=settlement') ||
              url.contains('transaction_status=capture')) {
            Navigator.pop(context);
            widget.onSuccess();
          } else if (url.contains('transaction_status=pending')) {
            Navigator.pop(context);
            widget.onPending();
          } else if (url.contains('transaction_status=deny') ||
              url.contains('transaction_status=cancel') ||
              url.contains('transaction_status=expire')) {
            Navigator.pop(context);
            widget.onError();
          }
        },
      ))
      ..loadRequest(Uri.parse(
          'https://app.sandbox.midtrans.com/snap/v2/vtweb/${widget.snapToken}'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1A4229),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: WebViewWidget(controller: _controller),
    );
  }
}
