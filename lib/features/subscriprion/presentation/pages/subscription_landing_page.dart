import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/splash_background.dart';
import 'package:baby_care/features/profile/presentation/state/profile_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:go_router/go_router.dart';

const subscriptionLandingUrl = 'https://landing.babejigiminidegi.com.tm';

class SubscriptionLandingPage extends StatefulWidget {
  const SubscriptionLandingPage({super.key});

  @override
  State<SubscriptionLandingPage> createState() =>
      _SubscriptionLandingPageState();
}

class _SubscriptionLandingPageState extends State<SubscriptionLandingPage>
    with WidgetsBindingObserver {
  int _progress = 0;
  var _sawBackground = false;
  var _syncing = false;
  var _closed = false;
  var _wasSubscribed = false;
  DateTime? _previousEnd;

  @override
  void initState() {
    super.initState();
    final state = context.read<ProfileCubit>().state;
    if (state is ProfileLoaded) {
      _wasSubscribed = state.user.isSubscribed;
      _previousEnd = state.user.subscriptionEndsAt;
    }
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _sawBackground = true;
      return;
    }
    if (state != AppLifecycleState.resumed || !_sawBackground) return;
    _sawBackground = false;
    _syncSubscription();
  }

  void _close() {
    if (_closed || !mounted) return;
    _closed = true;
    context.pop();
  }

  bool _subscriptionChanged(ProfileState state) {
    if (state is! ProfileLoaded) return false;
    if (!_wasSubscribed && state.user.isSubscribed) return true;
    final end = state.user.subscriptionEndsAt;
    return _wasSubscribed && end != null && end != _previousEnd;
  }

  Future<void> _onBack() async {
    await _syncSubscription(closeWhenUnchanged: true);
  }

  Future<void> _syncSubscription({bool closeWhenUnchanged = false}) async {
    if (_closed) return;
    if (_syncing) {
      if (closeWhenUnchanged) _close();
      return;
    }
    _syncing = true;
    final profile = context.read<ProfileCubit>();
    try {
      for (var attempt = 0; attempt < 5; attempt++) {
        if (attempt > 0) {
          await Future<void>.delayed(const Duration(milliseconds: 800));
          if (!mounted || _closed) return;
        }
        await profile.refresh();
        if (!mounted || _closed) return;
        if (_subscriptionChanged(profile.state)) {
          _close();
          return;
        }
      }
      if (closeWhenUnchanged) _close();
    } finally {
      _syncing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SplashBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l10n.subscription_title),
          leading: BackButton(onPressed: _onBack),
        ),
        body: ColoredBox(
          color: AppColors.card,
          child: Column(
            children: [
              if (_progress > 0 && _progress < 100)
                LinearProgressIndicator(value: _progress / 100),
              Expanded(
                child: InAppWebView(
                  initialUrlRequest: URLRequest(
                    url: WebUri(subscriptionLandingUrl),
                  ),
                  initialSettings: InAppWebViewSettings(
                    javaScriptEnabled: true,
                    javaScriptCanOpenWindowsAutomatically: true,
                    supportMultipleWindows: true,
                    thirdPartyCookiesEnabled: true,
                    domStorageEnabled: true,
                    databaseEnabled: true,
                  ),
                  onProgressChanged: (controller, progress) {
                    if (!mounted) return;
                    setState(() => _progress = progress);
                  },
                  onCreateWindow: (controller, createWindowAction) async {
                    await controller.loadUrl(
                      urlRequest: createWindowAction.request,
                    );
                    return true;
                  },
                  onReceivedServerTrustAuthRequest:
                      (controller, challenge) async {
                        return ServerTrustAuthResponse(
                          action: ServerTrustAuthResponseAction.PROCEED,
                        );
                      },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
