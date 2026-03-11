import 'dart:async';

import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/constants/strings/assets_manager.dart';
import 'package:baby_care/core/storage/app_prefs.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final _appPreferences = locator<AppPreferences>();

  @override
  void initState() {
    super.initState();
    // Start delay after initializing state
    Future.delayed(const Duration(seconds: 6), _goNext);
  }

  void _goNext() async {
    //  final authState = context.read<AuthBloc>().state;

    if (!mounted) return;

    // if (authState is Authenticated) {
    //   context.go(AppRoutes.home);
    // } else {
    _appPreferences.isOnBoardingScreenViewed().then((isNotFirstTime) {
      if (isNotFirstTime) {
        context.go(AppRoutes.home);
      } else {
        context.go(AppRoutes.language);
      }
    });
    // }
  }

  @override
  Widget build(BuildContext context) {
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
              ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: Image.asset(
                  ImageAssets.logo,
                  width: 200,
                  height: 200,
                  fit: BoxFit.fill,
                ),
              ),
              SizedBox(height: 80),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  AppLocalizations.of(context)!.splash_welcome_message,
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
