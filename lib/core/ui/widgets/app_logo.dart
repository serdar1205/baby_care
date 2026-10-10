import 'package:baby_care/core/constants/strings/assets_manager.dart';
import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 56,
    this.asset = ImageAssets.appBarLogo,
  });

  final double size;
  final String asset;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      height: size,
      width: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );
  }
}

class LogoSection extends StatelessWidget {
  const LogoSection(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          const AppLogo(),
        ],
      ),
    );
  }
}
