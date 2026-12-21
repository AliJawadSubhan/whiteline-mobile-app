import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaytabsWebViewScreen extends StatefulWidget {
  final String checkoutUrl;
  final String bookingId;

  /// Called when the WebView redirects to the success/failure callback URL.
  /// The parent screen is responsible for calling confirm-payment with the
  /// bookingId + checkoutId, then handling navigation.
  final void Function(String bookingId) onRedirectDetected;

  const PaytabsWebViewScreen({
    super.key,
    required this.checkoutUrl,
    required this.bookingId,
    required this.onRedirectDetected,
  });

  @override
  State<PaytabsWebViewScreen> createState() => _PaytabsWebViewScreenState();
}

class _PaytabsWebViewScreenState extends State<PaytabsWebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _redirectHandled = false;
  Timer? _redirectTimer;

  /// How long to wait on the success page before dismissing.
  static const Duration _redirectDelay = Duration(seconds: 1);

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) setState(() => _isLoading = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _isLoading = false);
          },
          onNavigationRequest: (request) {
            final url = request.url.toLowerCase();
            print("CALLBACK URL ${url}");
            final isCallback = url.contains('whitelineglobal');

            if (isCallback && !_redirectHandled) {
              _redirectHandled = true;

              // Let the callback URL load so the user sees the
              // "payment successful" page, then dismiss after a delay.
              if (mounted) setState(() => _isLoading = true);
              // _redirectTimer = Timer(_redirectDelay, _finishAndPop);
              _finishAndPop();

              return NavigationDecision.navigate;
            }
            return NavigationDecision.navigate;
          },
          onWebResourceError: (error) {
            debugPrint('WebView error: ${error.description}');
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.checkoutUrl));
  }

  @override
  void dispose() {
    _redirectTimer?.cancel();
    super.dispose();
  }

  void _finishAndPop() {
    if (!mounted) return;
    widget.onRedirectDetected(widget.bookingId);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('complete_payment_title'.tr()),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            // if (_redirectHandled) return;
            widget.onRedirectDetected(widget.bookingId);
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading && !_redirectHandled)
            const LinearProgressIndicator(
              color: Color(0xFF11A0B3),
              backgroundColor: Colors.transparent,
            ),

          // Overlay shown during the post-redirect wait
          // if (_redirectHandled) _buildWaitingOverlay(),
        ],
      ),
    );
  }

  Widget _buildWaitingOverlay() {
    return Positioned.fill(
      child: AnimatedOpacity(
        opacity: 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          // Semi-transparent so the success page stays partially visible
          color: Colors.black.withOpacity(0.35),
          alignment: Alignment.center,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Color(0xFF11A0B3),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Finalizing your payment…',
                  style: TextStyle(
                    color: Color(0xFF20272A),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Please wait a moment',
                  style: TextStyle(
                    color: const Color(0xFF868787),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
