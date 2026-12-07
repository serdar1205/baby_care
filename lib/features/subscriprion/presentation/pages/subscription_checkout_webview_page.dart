import 'dart:async';

import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/splash_background.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:go_router/go_router.dart';

/// Host suffixes used for SSL trust logging (MPI / banks / app callback domain).
const _paymentDomains = [
  'rysgalbank.tm',
  'senagatbank.com.tm',
  'mpi.gov.tm',
  'gov.tm',
  'babejigiminidegi.com.tm',
];

const _checkoutUserAgent =
    'Mozilla/5.0 (Linux; Android 10; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36';

class SubscriptionCheckoutWebViewPage extends StatefulWidget {
  const SubscriptionCheckoutWebViewPage({super.key, required this.checkoutUri});

  final Uri checkoutUri;

  @override
  State<SubscriptionCheckoutWebViewPage> createState() =>
      _SubscriptionCheckoutWebViewPageState();
}

class _SubscriptionCheckoutWebViewPageState
    extends State<SubscriptionCheckoutWebViewPage> {
  int _progress = 0;
  Timer? _paymentResultTimer;
  bool _completionScheduled = false;

  @override
  void dispose() {
    _paymentResultTimer?.cancel();
    super.dispose();
  }

  bool _isKnownPaymentDomainHost(String host) {
    final h = host.toLowerCase();
    for (final domain in _paymentDomains) {
      if (h == domain || h.endsWith('.$domain')) {
        return true;
      }
    }
    return false;
  }

  bool _isPaymentCompleteUrl(String urlStr) {
    final lower = urlStr.toLowerCase();
    if (!lower.contains('babejigiminidegi.com.tm')) {
      return false;
    }
    return lower.contains('/payment/result') ||
        lower.contains('/api/payment/complete');
  }

  Future<ServerTrustAuthResponse?> _onReceivedServerTrustAuthRequest(
    InAppWebViewController controller,
    URLAuthenticationChallenge challenge,
  ) async {
    final host = challenge.protectionSpace.host;
    final known = _isKnownPaymentDomainHost(host);
    debugPrint('[WebView] SSL: host=$host knownPaymentDomain=$known');
    if (!known) {
      debugPrint('[WebView] SSL_WARNING: proceeding for unknown host $host');
    }
    return ServerTrustAuthResponse(
      action: ServerTrustAuthResponseAction.PROCEED,
    );
  }

  void _leave() {
    if (!mounted) return;
    context.pop(true);
  }

  void _schedulePaymentCompletion(bool success) {
    if (_completionScheduled || !mounted) return;
    _completionScheduled = true;
    _paymentResultTimer?.cancel();
    _paymentResultTimer = Timer(const Duration(seconds: 4), () {
      if (!mounted) return;
      context.pop(success);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final initialRequest = URLRequest(
      url: WebUri(widget.checkoutUri.toString()),
    );

    return SplashBackground(
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          _leave();
        },
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(l10n.payment_webview_title),
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: _leave,
            ),
          ),
          body: ColoredBox(
            color: AppColors.card,
            child: Column(
              children: [
                if (_progress > 0 && _progress < 100)
                  LinearProgressIndicator(value: _progress / 100),
                Expanded(
                  child: InAppWebView(
                    initialUrlRequest: initialRequest,
                    initialSettings: InAppWebViewSettings(
                      javaScriptEnabled: true,
                      javaScriptCanOpenWindowsAutomatically: true,
                      supportMultipleWindows: true,
                      mixedContentMode:
                          MixedContentMode.MIXED_CONTENT_ALWAYS_ALLOW,
                      thirdPartyCookiesEnabled: true,
                      useShouldOverrideUrlLoading: true,
                      userAgent: _checkoutUserAgent,
                      domStorageEnabled: true,
                      databaseEnabled: true,
                    ),
                    onProgressChanged: (controller, progress) {
                      if (!mounted) return;
                      setState(() => _progress = progress);
                    },
                    shouldOverrideUrlLoading:
                        (controller, navigationAction) async {
                          final url = navigationAction.request.url;
                          debugPrint(
                            '[WebView] shouldOverrideUrlLoading: $url',
                          );
                          return NavigationActionPolicy.ALLOW;
                        },
                    onLoadStart: (controller, url) {
                      debugPrint('[WebView] onLoadStart: $url');
                    },
                    onLoadStop: (controller, url) async {
                      debugPrint('[WebView] onLoadStop: $url');
                      if (url == null) return;
                      final urlStr = url.toString();
                      if (_isPaymentCompleteUrl(urlStr)) {
                        final success = urlStr.contains('status=success');
                        _schedulePaymentCompletion(success);
                      }
                    },
                    onReceivedError: (controller, request, error) {
                      debugPrint(
                        '[WebView] onReceivedError: url=${request.url} '
                        'code=${error.type} desc=${error.description}',
                      );
                    },
                    onReceivedHttpError: (controller, request, errorResponse) {
                      debugPrint(
                        '[WebView] onReceivedHttpError: url=${request.url} '
                        'status=${errorResponse.statusCode}',
                      );
                    },
                    onReceivedServerTrustAuthRequest:
                        _onReceivedServerTrustAuthRequest,
                    shouldAllowDeprecatedTLS: (controller, challenge) async {
                      final host = challenge.protectionSpace.host;
                      debugPrint(
                        '[WebView] shouldAllowDeprecatedTLS: host=$host',
                      );
                      return ShouldAllowDeprecatedTLSAction.ALLOW;
                    },
                    onConsoleMessage: (controller, consoleMessage) {
                      debugPrint(
                        '[WebView] onConsoleMessage: '
                        '${consoleMessage.messageLevel}: ${consoleMessage.message}',
                      );
                    },
                    onCreateWindow: (controller, createWindowAction) async {
                      debugPrint(
                        '[WebView] onCreateWindow: '
                        '${createWindowAction.request.url}',
                      );
                      await controller.loadUrl(
                        urlRequest: createWindowAction.request,
                      );
                      return true;
                    },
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
