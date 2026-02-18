import 'package:baby_care/core/constants/strings/assets_manager.dart';
import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
        borderRadius: BorderRadius.circular(100),
        child: Image.asset(ImageAssets.logo,height: 65,width: 65,fit: BoxFit.cover,));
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
            child: Text(
              title,
              style: Theme
                  .of(context)
                  .textTheme
                  .titleLarge,
            ),
          ),
          AppLogo(),
        ],
      ),
    );
  }
}
