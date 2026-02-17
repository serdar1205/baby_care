import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';

class Splash2Page extends StatefulWidget {
  const Splash2Page({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _Splash2PageState createState() => _Splash2PageState();
}

class _Splash2PageState extends State<Splash2Page> {
  @override
  void initState() {
    super.initState();
    // Start delay after initializing state
    Future.delayed(const Duration(seconds: 5), _goNext);
  }

  void _goNext() async {
    //  final authState = context.read<AuthBloc>().state;
    //
    //  if (!mounted) return;
    //
    //  if (authState is Authenticated) {
    //    // Fetch companies data
    // //   context.read<CompanyCubit>().getCompanies(1);
    //    context.go(AppRoutes.orderPage);
    //  } else {
    //    context.go(AppRoutes.loginPage);
    //  }
    context.go(AppRoutes.register);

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
            ],
          ),
        ),
      ),
    );
  }
}
