import 'package:baby_care/core/states/language_cubit.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/feautures/auth/presentation/state/auth/auth_bloc.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

enum AppLang { ru, tm }

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.profile),
        actions: [
          const LanguageSwitcher(),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card(l10n.user, l10n.userSub, () {
            context.push(AppRoutes.user);
          }),
          const SizedBox(height: 12),
          _card(l10n.subscription_title, l10n.subscriptionSub, () {
            context.push(AppRoutes.subscription);
          }),
          const SizedBox(height: 12),
          _card(l10n.payment_history, l10n.paymentsSub, () {
            context.push(AppRoutes.payments);
          }),
          const SizedBox(height: 12),

          ElevatedButton(
            onPressed: () {},
            child: Text(l10n.subscription_buy),
          ),

          const SizedBox(height: 8),

          OutlinedButton(
            onPressed: () {
              context.read<AuthBloc>().add(LogOutEvent());
              context.go(AppRoutes.splash1);
            },
            child: Text(l10n.logout),
          ),
        ],
      ),
    );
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

class LanguageSwitcher extends StatelessWidget {
  const LanguageSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LanguageCubit>().state;

    return DropdownButtonHideUnderline(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: DropdownButton<Locale>(
          value: locale,
          icon: const Icon(Icons.expand_more_rounded),
          items: const [
            DropdownMenuItem(
              value: Locale('ru'),
              child: Text('RU'),
            ),
            DropdownMenuItem(
              value: Locale('tr'),
              child: Text('TM'),
            ),
          ],
          onChanged: (locale) {
            if (locale == null) return;

            final cubit = context.read<LanguageCubit>();

            if (locale.languageCode == 'ru') {
              cubit.setLanguage(AppLanguage.russian);
            } else {
              cubit.setLanguage(AppLanguage.turkmen);
            }
            context.go(AppRoutes.splash1);
          },
        ),
      ),
    );
  }
}

