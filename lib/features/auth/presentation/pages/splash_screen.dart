import 'dart:async';

import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/constants/strings/assets_manager.dart';
import 'package:baby_care/core/constants/store_urls.dart';
import 'package:baby_care/core/storage/app_prefs.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/widgets/app_logo.dart';
import 'package:baby_care/core/utils/open_url.dart';
import 'package:baby_care/features/app_version/data/app_version_repository.dart';
import 'package:baby_care/features/app_version/data/models/app_version_dto.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _splashDuration = Duration(seconds: 3);

  final _appPreferences = locator<AppPreferences>();

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<AppVersionInfo?> _checkVersion() async {
    try {
      final result = await locator<AppVersionRepository>().checkCurrent();
      if (result.isSuccess) return result.data;
    } catch (_) {
      // Fail-open: continue into the app when the check cannot run.
    }
    return null;
  }

  Future<void> _start() async {
    final results = await Future.wait<Object?>([
      Future<void>.delayed(_splashDuration),
      _checkVersion(),
    ]);
    if (!mounted) return;

    final version = results[1] as AppVersionInfo?;
    if (version != null && version.forceUpdate) {
      context.go(AppRoutes.forceUpdate);
      return;
    }
    if (version != null && version.updateAvailable) {
      await _showSoftUpdateDialog();
      if (!mounted) return;
    }

    await _goNext();
  }

  Future<void> _showSoftUpdateDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final shouldUpdate = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return AlertDialog(
          title: Text(l10n.soft_update_title),
          content: Text(l10n.soft_update_body),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.soft_update_later),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.soft_update_now),
            ),
          ],
        );
      },
    );
    if (shouldUpdate == true) {
      await openAttachmentUrl(StoreUrls.current());
    }
  }

  Future<void> _goNext() async {
    if (!mounted) return;
    final isNotFirstTime = await _appPreferences.isOnBoardingScreenViewed();
    if (!mounted) return;
    if (isNotFirstTime) {
      context.go(AppRoutes.home);
      return;
    }
    await locator<AppPreferences>().setOnBoardingScreenViewed();
    if (!mounted) return;
    context.go(AppRoutes.splash2);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final welcomeSubtitleStyle = Theme.of(
      context,
    ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 24);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(ImageAssets.splashBackground),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AppLogo(size: 220, asset: ImageAssets.logo),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.splash_welcome_brand,
                      style: welcomeSubtitleStyle?.copyWith(fontSize: 30),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      l10n.splash_welcome_subtitle,
                      style: welcomeSubtitleStyle,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
