import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/constants/strings/assets_manager.dart';
import 'package:baby_care/core/storage/app_prefs.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/features/auth/presentation/state/auth/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';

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
    Future.delayed(const Duration(seconds: 3), _goNext);
  }

  void _goNext() async {
    final authState = context.read<AuthBloc>().state;

    if (!mounted) return;

    if (authState is Authenticated) {
      context.go(AppRoutes.home);
    } else {
      _appPreferences.isOnBoardingScreenViewed().then((isNotFirstTime) {
        if (isNotFirstTime) {

            context.go(AppRoutes.register);

        } else {

            context.go(AppRoutes.language);

        }
      });

    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, AppColors.primary],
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
              SizedBox(height: 30),
              Text(
                'Bäbejigmiň idegi döwrebap maslahat beriş onlaýn platformasyna hoş geldiňiz!',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
