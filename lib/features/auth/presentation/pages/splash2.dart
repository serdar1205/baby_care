import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class Splash2Page extends StatelessWidget {
  const Splash2Page({super.key});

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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Opacity(
                opacity: 0.2,
                child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: ImageWithShimmer(imageUrl: '', width: 300, height: 300)),
              ),
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  '''Bäbejigmiň idegi onlaýn platformasy göwrelilik döwründe bolan aýallar we 3 ýaşa çenli çagalary bolan eneler üçin niýetlenen. Programmanyň içinde göwrelilik döwri aýma-aý, bäbeklik döwri we 3 ýaşa çenli çagalaryň sagdyn, rahat we dogry ýetişmekligi üçin peýdaly maslahatlar ýerleşdirildi. maglumatlar lukmançylyk biliminiň esasynda çaga lukmanlarynyň çagalar bilen iş tejribesiniň esasynda, ene-atalaryň iň köp berýän soragyna we ýüze çykýan kynçylyklaryna laýyklykda taýynlandy.                             Programmadaky maslahatlar we maglumatlar BEJERGI MAKSATLY DÄL. Diňe maglumat çeşmesi, ýaş enelere sosial goldaw maksatly ýazylan. Eger-de çagaňyzda ýa-da özüňizde bir biynjalyklyk dörese haýal etmän lukmana ýüz tutmaly.''',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.start,
                ),
              ),
              ElevatedButton(
                onPressed:(){
                  context.go(AppRoutes.register);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  disabledBackgroundColor: AppColors.buttonDisabled,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Продолжить',
                  style: TextStyle(
                    color: AppColors.textOnPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
