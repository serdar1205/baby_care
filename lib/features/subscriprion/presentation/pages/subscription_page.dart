import 'package:baby_care/core/ui/restart_widget.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/splash_background.dart';
import 'package:baby_care/features/profile/presentation/state/profile_cubit.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_plan.dart';
import 'package:baby_care/features/subscriprion/presentation/state/subscription/subscription_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class SubscriptionDetailsPage extends StatelessWidget {
  const SubscriptionDetailsPage({super.key});

  static String _formatDate(BuildContext context, DateTime? date) {
    if (date == null) return '—';
    return DateFormat('dd.MM.yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SplashBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l10n.subscription_title),
          automaticallyImplyLeading: true,
        ),
        body: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, profileState) {
            if (profileState is ProfileLoaded) {
              final user = profileState.user;
              final statusLabel = user.isSubscribed
                  ? l10n.subscription_active
                  : l10n.subscription_inactive;
              final expiry = user.isSubscribed
                  ? _formatDate(context, user.subscriptionEndsAt)
                  : '—';
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _SummaryCard(
                    children: [
                      _InfoRow(l10n.subscription_status, statusLabel),
                      _InfoRow(l10n.subscription_expiry, expiry),
                      // const _PlansInfoRow(),
                      // _InfoRow(
                      //   l10n.subscription_activation_method,
                      //   l10n.subscription_activation_online,
                      // ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 48,
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        await context.push(AppRoutes.subscriptionPayment);
                        if (!context.mounted) return;
                        final profileCubit = context.read<ProfileCubit>();
                        await profileCubit.refresh();
                        final next = profileCubit.state;
                        if (next is ProfileLoaded && next.user.isSubscribed) {
                          if (!context.mounted) return;
                          RestartWidget.restartApp(context);
                        }
                      },
                      child: Text(l10n.subscription_renew),
                    ),
                  ),
                ],
              );
            }
            if (profileState is ProfileError) {
              return Center(child: Text(l10n.error_load_profile));
            }
            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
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
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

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

// class _PlansInfoRow extends StatelessWidget {
//   const _PlansInfoRow();
//
//   String _planName(BuildContext context, SubscriptionPlan plan) {
//     final code = Localizations.localeOf(context).languageCode.toLowerCase();
//     final tm = plan.nameTm.trim();
//     final ru = plan.nameRu.trim();
//     if (code == 'ru') {
//       if (ru.isNotEmpty) return ru;
//       if (tm.isNotEmpty) return tm;
//     } else {
//       if (tm.isNotEmpty) return tm;
//       if (ru.isNotEmpty) return ru;
//     }
//     return '${plan.days} days';
//   }
//
//   String _price(double value) {
//     if (value == value.roundToDouble()) return value.toStringAsFixed(0);
//     return value.toStringAsFixed(2);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final l10n = AppLocalizations.of(context)!;
//     return BlocBuilder<SubscriptionCubit, SubscriptionState>(
//       builder: (context, state) {
//         if (state is SubscriptionSuccess && state.plans.isNotEmpty) {
//           final labels = state.plans
//               .map(
//                 (plan) =>
//                     '${_planName(context, plan)} (${_price(plan.price)} ${plan.currency})',
//               )
//               .join(', ');
//           return _InfoRow(l10n.subscription_plan, labels);
//         }
//         if (state is SubscriptionLoading || state is SubscriptionIdle) {
//           return _InfoRow(l10n.subscription_plan, '...');
//         }
//         return _InfoRow(l10n.subscription_plan, l10n.subscription_plan_price);
//       },
//     );
//   }
// }
