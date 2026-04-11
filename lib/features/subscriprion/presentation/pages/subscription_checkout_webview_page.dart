import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/splash_background.dart';
import 'package:baby_care/features/profile/presentation/state/profile_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:webview_flutter/webview_flutter.dart';

class SubscriptionCheckoutWebViewPage extends StatefulWidget {
  const SubscriptionCheckoutWebViewPage({super.key, required this.checkoutUri});

  final Uri checkoutUri;

  @override
  State<SubscriptionCheckoutWebViewPage> createState() =>
      _SubscriptionCheckoutWebViewPageState();
}

class _SubscriptionCheckoutWebViewPageState
    extends State<SubscriptionCheckoutWebViewPage> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(widget.checkoutUri);
  }

  Future<void> _onLeave() async {
    await context.read<ProfileCubit>().refresh();
    if (!mounted) return;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SplashBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l10n.payment_webview_title),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: _onLeave,
          ),
        ),
        body: ColoredBox(
          color: AppColors.card,
          child: WebViewWidget(controller: _controller),
        ),
      ),
    );
  }
}
