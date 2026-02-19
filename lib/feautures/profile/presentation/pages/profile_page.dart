import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum AppLang { ru, tm }

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  AppLang _lang = AppLang.ru;

  @override
  Widget build(BuildContext context) {
    final t = _texts();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(t.profile),
        actions: [
          _LanguageSwitcher(
            value: _lang,
            onChanged: (v) => setState(() => _lang = v),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card(t.user, t.userSub, () {
            context.push(AppRoutes.user);
          }),
          const SizedBox(height: 12),
          _card(t.subscription, t.subscriptionSub, () {
            context.push(AppRoutes.subscription);
          }),
          const SizedBox(height: 12),
          _card(t.payments, t.paymentsSub, () {
            context.push(AppRoutes.payments);
          }),
          const SizedBox(height: 12),

          ElevatedButton(
            onPressed: () {},
            child: Text(t.subscribeBtn),
          ),

          const SizedBox(height: 8),

          OutlinedButton(
            onPressed: () {},
            child: Text(t.logout),
          ),
        ],
      ),
    );
  }

  _ProfileTexts _texts() {
    switch (_lang) {
      case AppLang.tm:
        return const _ProfileTexts(
          profile: 'Profil',
          user: 'Ulanyjy',
          userSub: 'F.A.A., telefon, email',
          subscription: 'Abuna',
          subscriptionSub: 'Ýagdaýy / gutarýan senesi',
          payments: 'Tölegleriň taryhy',
          paymentsSub: 'Tölegler (gödek görnüş)',
          subscribeBtn: 'Abuna ýazylmak',
          logout: 'Çykmak',
        );
      case AppLang.ru:
      default:
        return const _ProfileTexts(
          profile: 'Профиль',
          user: 'Пользователь',
          userSub: 'ФИО, телефон, email',
          subscription: 'Подписка',
          subscriptionSub: 'Статус / дата окончания',
          payments: 'История оплат',
          paymentsSub: 'Список оплат (заглушка)',
          subscribeBtn: 'Оформить подписку',
          logout: 'Выйти',
        );
    }
  }

  Widget _card(String title, String subtitle, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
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

class _LanguageSwitcher extends StatelessWidget {
  final AppLang value;
  final ValueChanged<AppLang> onChanged;

  const _LanguageSwitcher({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: DropdownButton<AppLang>(
          value: value,
          icon: const Icon(Icons.expand_more_rounded),
          items: const [
            DropdownMenuItem(
              value: AppLang.ru,
              child: Text('RU'),
            ),
            DropdownMenuItem(
              value: AppLang.tm,
              child: Text('TM'),
            ),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

class _ProfileTexts {
  final String profile;
  final String user;
  final String userSub;
  final String subscription;
  final String subscriptionSub;
  final String payments;
  final String paymentsSub;
  final String subscribeBtn;
  final String logout;

  const _ProfileTexts({
    required this.profile,
    required this.user,
    required this.userSub,
    required this.subscription,
    required this.subscriptionSub,
    required this.payments,
    required this.paymentsSub,
    required this.subscribeBtn,
    required this.logout,
  });
}
