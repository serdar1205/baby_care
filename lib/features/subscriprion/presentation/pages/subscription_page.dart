import 'package:baby_care/core/ui/restart_widget.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/splash_background.dart';
import 'package:baby_care/features/profile/presentation/state/profile_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SubscriptionDetailsPage extends StatelessWidget {
  const SubscriptionDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SplashBackground(
      child: Scaffold(
          backgroundColor: Colors.transparent,

        appBar: AppBar(title: Text(l10n.subscription_title)),

        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _card(
              children: [
                _InfoRow(l10n.subscription_status, l10n.subscription_active),
                _InfoRow(l10n.subscription_expiry, '2026-03-17'),
                _InfoRow(l10n.subscription_plan, l10n.subscription_plan_price),
                _InfoRow(
                  l10n.subscription_activation_method,
                  l10n.subscription_activation_online,
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: ()async {
                  // TODO: open subscription/payment page
           final       profileCubit =     context.read<ProfileCubit>();
           final router = GoRouter.of(context);


                await profileCubit.refresh();

                final profileState = profileCubit.state;
                if (profileState is ProfileLoaded && profileState.user.isSubscribed) {
                  if (!context.mounted) return;
                  // RestartWidget.restartApp(router);
                  router.go(AppRoutes.splash1);
                }

                },
                child: Text(l10n.subscription_renew),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: children),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
