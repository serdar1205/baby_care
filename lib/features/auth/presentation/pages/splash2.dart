import 'package:baby_care/core/constants/strings/assets_manager.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class Splash2Page extends StatelessWidget {
  const Splash2Page({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const warningText =
        'Eger sizde ýa-da çagaňyzda haýsydyr bir näsazlyk ýüze çyksa, hökman we gijikdirmän lukmana ýüz tutuň.';
    final disclaimerText = l10n.splash_disclaimer;
    final baseText = disclaimerText.replaceFirst('\n\n$warningText', '');
    final bodyStyle =
        Theme.of(context).textTheme.bodyMedium ?? const TextStyle();
    final warningStyle = bodyStyle.copyWith(
      fontWeight: FontWeight.w700,
      fontSize: (bodyStyle.fontSize ?? 14) + 2,
    );
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          // color: Colors.white,
          image: DecorationImage(
            image: AssetImage(ImageAssets.splashBackground),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: ListView(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        ImageAssets.logo2,
                        fit: BoxFit.contain,
                        height: 300,
                      ),
                    ),
                  ),
                  // Opacity(
                  //   opacity: 0.2,
                  //   child: ClipRRect(
                  //     borderRadius: BorderRadius.circular(10),
                  //     child: Image.asset(
                  //       ImageAssets.main,
                  //
                  //       width: 300,
                  //       height: 300,
                  //     ),
                  //
                  //     // ImageWithShimmer(
                  //     //   imageUrl: AppStrings.img,
                  //     //   width: 300,
                  //     //   height: 300,
                  //     // ),
                  //   ),
                  // ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    margin: EdgeInsets.all(16.0),
                    padding: const EdgeInsets.all(16.0),
                    child: RichText(
                      textAlign: TextAlign.start,
                      text: TextSpan(
                        style: bodyStyle,
                        children: [
                          TextSpan(text: '$baseText\n\n'),
                          TextSpan(text: warningText, style: warningStyle),
                        ],
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      context.go(AppRoutes.home);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor: AppColors.buttonDisabled,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      l10n.agreement,
                      style: TextStyle(
                        color: AppColors.textOnPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
