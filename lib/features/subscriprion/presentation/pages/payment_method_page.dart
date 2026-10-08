import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/app_toast.dart';
import 'package:baby_care/core/ui/widgets/splash_background.dart';
import 'package:baby_care/features/profile/presentation/state/profile_cubit.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_payment_gateway.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_payment_status.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_plan.dart';
import 'package:baby_care/features/subscriprion/presentation/state/subscription/subscription_cubit.dart';
import 'package:baby_care/features/subscriprion/presentation/state/subscription_card_checkout/subscription_card_checkout_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class PaymentMethodPage extends StatefulWidget {
  const PaymentMethodPage({super.key});

  @override
  State<PaymentMethodPage> createState() => _PaymentMethodPageState();
}

class _PaymentMethodPageState extends State<PaymentMethodPage> {
  static const _promoCodeLength = 4;

  bool _showCardTariffs = false;
  final TextEditingController _promoCodeController = TextEditingController();
  String? _promoCodeErrorText;
  bool _isPromoDialogOpen = false;

  @override
  void dispose() {
    _promoCodeController.dispose();
    super.dispose();
  }

  void _showApiSuccessToast(BuildContext context, String? message) {
    final text = message?.trim();
    if (text == null || text.isEmpty) return;
    AppToast.show(context, text);
  }

  Future<SubscriptionPaymentGateway?> _selectBank(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return showModalBottomSheet<SubscriptionPaymentGateway>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.payment_bank_select_title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                _BankOptionTile(
                  title: l10n.payment_bank_rysgal,
                  onTap: () => Navigator.of(
                    context,
                  ).pop(SubscriptionPaymentGateway.rysgal),
                ),
                const SizedBox(height: 8),
                _BankOptionTile(
                  title: l10n.payment_bank_senagat,
                  onTap: () => Navigator.of(
                    context,
                  ).pop(SubscriptionPaymentGateway.senagat),
                ),
                const SizedBox(height: 8),
                _BankOptionTile(
                  title: l10n.payment_bank_halk,
                  onTap: () => Navigator.of(
                    context,
                  ).pop(SubscriptionPaymentGateway.halk),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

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

  Future<void> _openPromoCodeDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final checkoutCubit = context.read<SubscriptionCardCheckoutCubit>();
    _promoCodeController.clear();
    setState(() => _promoCodeErrorText = null);
    _isPromoDialogOpen = true;
    await showDialog<void>(
      context: context,
      useRootNavigator: false,
      builder: (dialogContext) {
        return BlocProvider<SubscriptionCardCheckoutCubit>.value(
          value: checkoutCubit,
          child:
              BlocBuilder<
                SubscriptionCardCheckoutCubit,
                SubscriptionCardCheckoutState
              >(
                buildWhen: (previous, current) =>
                    current is SubscriptionPromoRedeemLoading ||
                    current is SubscriptionPromoRedeemFailure ||
                    previous is SubscriptionPromoRedeemLoading ||
                    previous is SubscriptionPromoRedeemFailure,
                builder: (context, state) {
                  final isLoading = state is SubscriptionPromoRedeemLoading;
                  return StatefulBuilder(
                    builder: (dialogStateContext, setDialogState) {
                      final canSubmit =
                          _promoCodeController.text.trim().length ==
                          _promoCodeLength;
                      return AlertDialog(
                        title: Text(l10n.payment_method_promo_dialog_title),
                        titleTextStyle: Theme.of(
                          dialogStateContext,
                        ).textTheme.titleMedium,
                        content: TextField(
                          controller: _promoCodeController,
                          enabled: !isLoading,
                          keyboardType: TextInputType.number,
                          maxLength: _promoCodeLength,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          onChanged: (_) {
                            if (_promoCodeErrorText != null) {
                              _promoCodeErrorText = null;
                            }
                            setDialogState(() {});
                          },
                          decoration: InputDecoration(
                            hintText: l10n.payment_method_promo_code_hint,
                            errorText: _promoCodeErrorText,
                            counterText: '',
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: isLoading
                                ? null
                                : () => Navigator.of(dialogContext).pop(),
                            child: Text(l10n.payment_method_promo_cancel),
                          ),
                          FilledButton(
                            onPressed: (!canSubmit || isLoading)
                                ? null
                                : () {
                                    final code = _promoCodeController.text
                                        .trim();
                                    if (code.length != _promoCodeLength) {
                                      setDialogState(
                                        () => _promoCodeErrorText = l10n
                                            .payment_method_promo_validation_required,
                                      );
                                      return;
                                    }
                                    setDialogState(
                                      () => _promoCodeErrorText = null,
                                    );
                                    dialogStateContext
                                        .read<SubscriptionCardCheckoutCubit>()
                                        .redeemPromoCode(code: code);
                                  },
                            child: isLoading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(l10n.payment_method_promo_submit),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
        );
      },
    );
    _isPromoDialogOpen = false;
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
                child: const Text('Gaýtadan'),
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
                  onTap: () async {
                    final gateway = await _selectBank(context);
                    if (gateway == null || !context.mounted) return;
                    await context
                        .read<SubscriptionCardCheckoutCubit>()
                        .requestCheckoutUrl(planId: plan.id, gateway: gateway);
                  },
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
        appBar: AppBar(
          title: Text(l10n.payment_method_title),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () {
              if (!context.mounted) return;
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.home);
              }
            },
          ),
        ),
        body:
            BlocListener<
              SubscriptionCardCheckoutCubit,
              SubscriptionCardCheckoutState
            >(
              listenWhen: (prev, next) =>
                  next is SubscriptionCardCheckoutReady ||
                  next is SubscriptionCardCheckoutStatusResolved ||
                  next is SubscriptionCardCheckoutFailure ||
                  next is SubscriptionPromoRedeemSuccess ||
                  next is SubscriptionPromoRedeemFailure,
              listener: (context, state) {
                if (state is SubscriptionCardCheckoutReady) {
                  final session = state.session;
                  context.read<SubscriptionCardCheckoutCubit>().reset();
                  if (!context.mounted) return;
                  context
                      .push<bool>(
                        AppRoutes.subscriptionPaymentWeb,
                        extra: session.checkoutUri,
                      )
                      .then((_) async {
                        if (!context.mounted) return;
                        await context
                            .read<SubscriptionCardCheckoutCubit>()
                            .pollPaymentStatus(paymentId: session.paymentId);
                      });
                } else if (state is SubscriptionCardCheckoutStatusResolved) {
                  if (state.status == SubscriptionPaymentStatus.success) {
                    context.read<ProfileCubit>().refresh();
                    _showApiSuccessToast(context, state.message);
                  }
                } else if (state is SubscriptionCardCheckoutFailure) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(state.message)));
                  context.read<SubscriptionCardCheckoutCubit>().reset();
                } else if (state is SubscriptionPromoRedeemSuccess) {
                  if (_isPromoDialogOpen) {
                    Navigator.of(context).pop();
                    _isPromoDialogOpen = false;
                  }
                  _showApiSuccessToast(context, state.message);
                  context.read<ProfileCubit>().refresh();
                  context.read<SubscriptionCardCheckoutCubit>().reset();
                } else if (state is SubscriptionPromoRedeemFailure) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(state.message)));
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
                  const SizedBox(height: 12),
                  _MethodCard(
                    icon: Icons.redeem_rounded,
                    title: l10n.payment_method_promo_title,
                    onTap: () => _openPromoCodeDialog(context),
                  ),
                  const SizedBox(height: 24),
                  // BlocBuilder<
                  //   SubscriptionCardCheckoutCubit,
                  //   SubscriptionCardCheckoutState
                  // >(
                  //   buildWhen: (p, c) =>
                  //       c is SubscriptionCardCheckoutStatusResolved ||
                  //       p is SubscriptionCardCheckoutStatusResolved,
                  //   builder: (context, state) {
                  //     if (state is! SubscriptionCardCheckoutStatusResolved) {
                  //       return const SizedBox.shrink();
                  //     }
                  //     return Container(
                  //       padding: const EdgeInsets.all(12),
                  //       decoration: BoxDecoration(
                  //         color: AppColors.card,
                  //         borderRadius: BorderRadius.circular(10),
                  //         border: Border.all(color: AppColors.border),
                  //       ),
                  //       child: Text(
                  //         _statusMessage(context, state.status),
                  //         style: const TextStyle(
                  //           color: AppColors.textPrimary,
                  //           fontWeight: FontWeight.w600,
                  //         ),
                  //       ),
                  //     );
                  //   },
                  // ),
                  // BlocBuilder<
                  //   SubscriptionCardCheckoutCubit,
                  //   SubscriptionCardCheckoutState
                  // >(
                  //   buildWhen: (p, c) =>
                  //       c is SubscriptionCardCheckoutCheckoutLoading ||
                  //       p is SubscriptionCardCheckoutCheckoutLoading ||
                  //       c is SubscriptionCardCheckoutStatusPolling ||
                  //       p is SubscriptionCardCheckoutStatusPolling,
                  //   builder: (context, state) {
                  //     if (state is SubscriptionCardCheckoutCheckoutLoading) {
                  //       return const _LoadingBlock();
                  //     }
                  //     if (state is SubscriptionCardCheckoutStatusPolling) {
                  //       return _LoadingBlock(
                  //         label: l10n.payment_status_polling_attempt(
                  //           state.attempt,
                  //           state.maxAttempts,
                  //         ),
                  //       );
                  //     }
                  //     return const SizedBox.shrink();
                  //   },
                  // ),
                ],
              ),
            ),
      ),
    );
  }
}

// class _LoadingBlock extends StatelessWidget {
//   const _LoadingBlock({this.label});
//
//   final String? label;
//
//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(24),
//         child: Column(
//           children: [
//             const CircularProgressIndicator(),
//             if (label != null) ...[
//               const SizedBox(height: 10),
//               Text(
//                 label!,
//                 style: const TextStyle(
//                   color: AppColors.textSecondary,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }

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

class _BankOptionTile extends StatelessWidget {
  const _BankOptionTile({required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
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
              const Icon(Icons.account_balance_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
