import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/splash_background.dart';
import 'package:baby_care/features/subscriprion/presentation/state/subscription_card_checkout/subscription_card_checkout_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class PaymentMethodPage extends StatelessWidget {
  const PaymentMethodPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SplashBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l10n.payment_method_title)),
        body:
            BlocListener<
              SubscriptionCardCheckoutCubit,
              SubscriptionCardCheckoutState
            >(
              listenWhen: (prev, next) =>
                  next is SubscriptionCardCheckoutReady ||
                  next is SubscriptionCardCheckoutFailure,
              listener: (context, state) {
                if (state is SubscriptionCardCheckoutReady) {
                  final uri = state.checkoutUri;
                  context.read<SubscriptionCardCheckoutCubit>().reset();
                  if (!context.mounted) return;
                  context.push(AppRoutes.subscriptionPaymentWeb, extra: uri);
                } else if (state is SubscriptionCardCheckoutFailure) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(state.message)));
                  context.read<SubscriptionCardCheckoutCubit>().reset();
                }
              },
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    l10n.payment_method_subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _MethodCard(
                    icon: Icons.credit_card_rounded,
                    title: l10n.payment_method_card_title,
                    // subtitle: l10n.payment_method_card_subtitle,
                    onTap: () => context
                        .read<SubscriptionCardCheckoutCubit>()
                        .requestCheckoutUrl(),
                  ),
                  const SizedBox(height: 12),
                  _MethodCard(
                    icon: Icons.call,
                    title: l10n.payment_method_transfer_title,
                    // subtitle: l10n.payment_method_transfer_subtitle,
                    onTap: () =>
                        context.push(AppRoutes.subscriptionPaymentTransfer),
                  ),
                  const SizedBox(height: 24),
                  BlocBuilder<
                    SubscriptionCardCheckoutCubit,
                    SubscriptionCardCheckoutState
                  >(
                    buildWhen: (p, c) =>
                        c is SubscriptionCardCheckoutLoading ||
                        p is SubscriptionCardCheckoutLoading,
                    builder: (context, state) {
                      if (state is SubscriptionCardCheckoutLoading) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
      ),
    );
  }
}

class _MethodCard extends StatelessWidget {
  const _MethodCard({
    required this.icon,
    required this.title,
    // required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  // final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Icon(icon, size: 36, color: AppColors.textPrimary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Text(
                    //   subtitle,
                    //   style: const TextStyle(
                    //     color: AppColors.textSecondary,
                    //     fontWeight: FontWeight.w500,
                    //   ),
                    // ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
