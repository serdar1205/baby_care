import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/splash_background.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_plan.dart';
import 'package:baby_care/features/subscriprion/presentation/state/subscription/subscription_cubit.dart';
import 'package:baby_care/features/subscriprion/presentation/state/subscription_card_checkout/subscription_card_checkout_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class PaymentMethodPage extends StatefulWidget {
  const PaymentMethodPage({super.key});

  @override
  State<PaymentMethodPage> createState() => _PaymentMethodPageState();
}

class _PaymentMethodPageState extends State<PaymentMethodPage> {
  bool _showCardTariffs = false;

  String _planName(BuildContext context, SubscriptionPlan plan) {
    final code = Localizations.localeOf(context).languageCode.toLowerCase();
    final tm = plan.nameTm.trim();
    final ru = plan.nameRu.trim();
    if (code == 'ru') {
      if (ru.isNotEmpty) return ru;
      if (tm.isNotEmpty) return tm;
    } else {
      if (tm.isNotEmpty) return tm;
      if (ru.isNotEmpty) return ru;
    }
    return '${plan.days} days';
  }

  String _price(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toStringAsFixed(2);
  }

  Widget _buildCardTariffs() {
    return BlocBuilder<SubscriptionCubit, SubscriptionState>(
      builder: (context, state) {
        if (state is SubscriptionLoading || state is SubscriptionIdle) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(),
            ),
          );
        }
        if (state is SubscriptionFailure) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                state.message,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => context.read<SubscriptionCubit>().loadPlans(),
                child: const Text('Retry'),
              ),
            ],
          );
        }
        if (state is SubscriptionSuccess) {
          return Column(
            children: [
              for (final plan in state.plans) ...[
                _TariffCard(
                  title:
                      '${_planName(context, plan)} - ${_price(plan.price)} ${plan.currency}',
                  onTap: () => context
                      .read<SubscriptionCardCheckoutCubit>()
                      .requestCheckoutUrl(planId: plan.id),
                ),
                const SizedBox(height: 10),
              ],
            ],
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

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
                    onTap: () =>
                        setState(() => _showCardTariffs = !_showCardTariffs),
                  ),
                  if (_showCardTariffs) ...[
                    const SizedBox(height: 10),
                    _buildCardTariffs(),
                  ],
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

class _TariffCard extends StatelessWidget {
  const _TariffCard({required this.title, required this.onTap});

  final String title;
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
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.open_in_new_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
