import 'package:baby_care/core/constants/strings/assets_manager.dart';
import 'package:flutter/material.dart';

/// Wraps [child] with the same background image used on the splash screen.
class SplashBackground extends StatelessWidget {
  const SplashBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(ImageAssets.splashBackground),
            fit: BoxFit.cover,
          ),
        ),
        child: child,
      ),
    );
  }
}
