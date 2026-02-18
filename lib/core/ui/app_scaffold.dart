import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/app_logo.dart';
import 'package:flutter/material.dart';

class AppScaffold extends StatelessWidget {
  final String title;
  final Widget child;

  const AppScaffold({
    super.key,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(title,style:TextStyle(
          fontSize: 26,color: AppColors.primary
        ) ,),
        actions: const [
          AppLogo(),
          SizedBox(width: 12),
        ],
      ),
      body: SafeArea(child: child),//71 03 80 48
    );
  }
}

