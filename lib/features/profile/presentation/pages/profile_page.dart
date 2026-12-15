import 'package:baby_care/core/states/language_cubit.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/language_toggle.dart';
import 'package:baby_care/core/utils/open_url.dart';
import 'package:baby_care/features/articles/presentation/state/article_category/article_category_cubit.dart';
import 'package:baby_care/features/auth/presentation/state/auth/auth_bloc.dart';
import 'package:baby_care/features/banner/banner_cubit/banner_cubit.dart';
import 'package:baby_care/features/home/presentation/state/home_cubit.dart';
import 'package:baby_care/features/profile/presentation/state/profile_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _languageBusy = false;

  Future<void> _changeLanguage(AppLanguage language) async {
    if (_languageBusy) return;

    final languageCubit = context.read<LanguageCubit>();
    if (languageCubit.currentLanguage == language) return;

    setState(() => _languageBusy = true);
    try {
      await languageCubit.setLanguage(language);
      if (!mounted) return;

      // Lang header is stored before emit; refresh localized API content.
      final bannerCubit = context.read<BannerCubit>();
      final homeCubit = context.read<HomeCubit>();
      await Future.wait([
        bannerCubit.loadAll(['first', 'second', 'third']),
        homeCubit.loadNewArticles(),
        homeCubit.loadMainCategories(),
        homeCubit.loadNewVideos(),
      ]);
      if (!mounted) return;
      context.read<ArticleCategoriesCubit>().loadArticleCategories();
      if (context.read<AuthBloc>().state is Authenticated) {
        context.read<ProfileCubit>().refresh();
      }
    } finally {
      if (mounted) setState(() => _languageBusy = false);
    }
  }

  bool _isPaymentExempt(BuildContext context) {
    return context.select(
      (ProfileCubit cubit) => switch (cubit.state) {
        ProfileLoaded(:final user) => user.isPaymentExempt,
        _ => false,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(l10n.profile)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card(l10n.user, l10n.userSub, () {
            context.push(AppRoutes.user);
          }),
          const SizedBox(height: 12),
          if (!_isPaymentExempt(context)) ...[
            _card(l10n.subscription_title, l10n.subscriptionSub, () {
              context.push(AppRoutes.subscription);
            }),
            const SizedBox(height: 12),
          ],
          _LanguageCard(busy: _languageBusy, onChanged: _changeLanguage),
          const SizedBox(height: 12),
          if (!_isPaymentExempt(context)) ...[
            const _SubscriptionButton(),
            const SizedBox(height: 8),
          ],
          OutlinedButton(
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                barrierDismissible: false,
                builder: (_) => const _LogoutDialog(),
              );

              if (confirmed == true && context.mounted) {
                context.read<AuthBloc>().add(LogOutEvent());
                context.go(AppRoutes.splash1);
              }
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

class _SubscriptionButton extends StatelessWidget {
  const _SubscriptionButton();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, profileState) {
        final subscribed =
            profileState is ProfileLoaded && profileState.user.isSubscribed;
        final label = subscribed
            ? l10n.subscription_extend
            : l10n.subscription_buy;
        return ElevatedButton(
          onPressed: () => openSubscriptionLanding(context),
          child: Text(label),
        );
      },
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({required this.busy, required this.onChanged});

  final bool busy;
  final ValueChanged<AppLanguage> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.profile_language,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          LanguageToggle(busy: busy, onChanged: onChanged),
          if (busy) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(minHeight: 2),
          ],
        ],
      ),
    );
  }
}

class _LogoutDialog extends StatelessWidget {
  const _LogoutDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.logout_rounded,
              size: 40,
              color: AppColors.primary,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.logout,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.confirm_logout,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      l10n.logout,
                      style: const TextStyle(color: AppColors.textOnPrimary),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
