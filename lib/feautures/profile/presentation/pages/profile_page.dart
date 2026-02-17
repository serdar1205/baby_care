import 'package:baby_care/core/ui/routes/app_router.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Профиль')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card('Пользователь', 'ФИО, телефон, email', () {
            context.push(AppRoutes.user);
          }),
          const SizedBox(height: 12),
          _card('Подписка', 'Статус / дата окончания', () {
            context.push(AppRoutes.subscription);
          }),
          const SizedBox(height: 12),
          _card('История оплат', 'Список оплат (заглушка)', () {
            context.push(AppRoutes.payments);
          }),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {},
            child: const Text('Оформить подписку'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: () {}, child: const Text('Выйти')),
        ],
      ),
    );
  }

  Widget _card(String title, String subtitle, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
