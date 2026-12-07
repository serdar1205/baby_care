import 'package:baby_care/core/constants/strings/text_fonts.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/app_logo.dart';
import 'package:flutter/material.dart';

class AppScaffold extends StatelessWidget {
  final String? title;
  final Widget child;

  const AppScaffold({super.key, this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: title != null
            ? Text(
                title!,
                style: TextStyle(
                  fontSize: 26,
                  color: AppColors.primary,
                  fontFamily: TextFonts.natoSerif,
                ),
              )
            : Text.rich(
                TextSpan(
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                  children: [
                    TextSpan(
                      text: 'Balam ',
                      style: TextStyle(
                        color: AppColors.primaryDark,
                        fontFamily: TextFonts.natoSerif,
                      ),
                    ),
                    TextSpan(
                      text: 'care',
                      style: TextStyle(
                        color: AppColors.accentPink,
                        fontFamily: TextFonts.natoSerif,
                      ),
                    ),
                  ],
                ),
              ),
        actions: const [AppLogo(), SizedBox(width: 12)],
      ),
      body: SafeArea(child: child),
    );
  }
}
