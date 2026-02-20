import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';

class ChecklistsPage extends StatelessWidget {
  const ChecklistsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Чек-листы')),
      body: const Center(child: Text('Заглушка: чек-листы')),
    );
  }
}
