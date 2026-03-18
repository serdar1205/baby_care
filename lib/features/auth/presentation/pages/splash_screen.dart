import 'dart:async';

import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/constants/strings/assets_manager.dart';
import 'package:baby_care/core/constants/strings/text_fonts.dart';
import 'package:baby_care/core/storage/app_prefs.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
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
    // final authState = context.read<AuthBloc>().state;

    if (!mounted) return;

    _appPreferences.isOnBoardingScreenViewed().then((isNotFirstTime) {
      if (isNotFirstTime) {
        context.go(AppRoutes.home);
      } else {
        context.go(AppRoutes.language);
      }
    });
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
                  width: 300,
                  height: 300,
                  fit: BoxFit.fill,
                ),
              ),
              // SizedBox(height: 80),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                    ),
                    children: [
                      TextSpan(
                        text: 'Bäbejigmiň ',
                        style: TextStyle(color: AppColors.primaryDark, fontFamily: TextFonts.badScript),
                      ),
                      TextSpan(
                        text: 'idegi',
                        style: TextStyle(color: AppColors.accentPink,fontFamily: TextFonts.badScript),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  AppLocalizations.of(context)!.splash_welcome_message,
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                      fontFamily: TextFonts.badScript
                  ),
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
