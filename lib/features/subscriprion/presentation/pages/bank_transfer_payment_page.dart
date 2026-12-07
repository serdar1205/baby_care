import 'package:baby_care/core/constants/subscription_payment_constants.dart';
import 'package:baby_care/core/localization/localized_content.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/splash_background.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_plan.dart';
import 'package:baby_care/features/subscriprion/presentation/state/subscription/subscription_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

class BankTransferPaymentPage extends StatelessWidget {
  const BankTransferPaymentPage({super.key});

  Future<void> _callAdmin(BuildContext context) async {
    final ok = await launchUrl(
      SubscriptionPaymentConstants.adminPhoneDialUri,
      mode: LaunchMode.externalApplication,
    );
    if (ok || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.error_open_dialer)),
    );
  }

  String _fallbackTariffLine(AppLocalizations l10n, BankTransferTariff t) {
    switch (t.durationMonths) {
      case 1:
        return l10n.payment_transfer_tariff_1_month(t.priceTmt);
      case 3:
        return l10n.payment_transfer_tariff_3_months(t.priceTmt);
      case 6:
        return l10n.payment_transfer_tariff_6_months(t.priceTmt);
      default:
        throw StateError('Unknown bank transfer tariff: ${t.durationMonths}');
    }
  }

  String _planTitle(BuildContext context, SubscriptionPlan plan) {
    final name = localizedContent(
      ru: plan.nameRu,
      tm: plan.nameTm,
      preferRussian:
          Localizations.localeOf(context).languageCode.toLowerCase() == 'ru',
    );
    if (name.isNotEmpty) return name;
    return '${plan.days} days';
  }

  String _priceLabel(double value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(2);
  }

  List<String> _fallbackTariffs(AppLocalizations l10n) {
    return SubscriptionPaymentConstants.bankTransferTariffs
        .map((tariff) => _fallbackTariffLine(l10n, tariff))
        .toList(growable: false);
  }

  Widget _buildTariffSection(BuildContext context, AppLocalizations l10n) {
    return BlocBuilder<SubscriptionCubit, SubscriptionState>(
      builder: (context, state) {
        if (state is SubscriptionLoading || state is SubscriptionIdle) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is SubscriptionSuccess) {
          final lines = state.plans
              .map(
                (plan) =>
                    '${_planTitle(context, plan)} - ${_priceLabel(plan.price)} ${plan.currency}',
              )
              .toList(growable: false);
          return _TariffList(lines: lines);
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
              _TariffList(lines: _fallbackTariffs(l10n)),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => context.read<SubscriptionCubit>().loadPlans(),
                child: Text(l10n.retry),
              ),
            ],
          );
        }

        return _TariffList(lines: _fallbackTariffs(l10n));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SplashBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l10n.payment_transfer_page_title)),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(16, 8, 16, 30),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () => _callAdmin(context),
              icon: const Icon(Icons.call),
              label: Text(l10n.payment_transfer_call_button),
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Telefon arkaly töleg etmegiň tapgyrlary:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                height: 1.35,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Telefon arkaly töleg sagat 09:00 - dan 18:00 aralygy kabul edilýär',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                height: 1.35,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.payment_transfer_tariffs_title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                fontSize: 15,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 12),
            _buildTariffSection(context, l10n),
            const SizedBox(height: 24),
            _StepRow(index: 1, text: 'Tarifler bilen tanyşyň we saýlaň.'),
            const SizedBox(height: 10),
            _StepRow(
              index: 2,
              text: 'Görkezilen belgä saýlan tarifiňiziň pul mukdaryny geçiriň',
            ),
            const SizedBox(height: 10),
            _StepRow(
              index: 3,
              text:
                  'Geçirim baradaky smsi skrinşot edip imodan görkezilen belgä ugradyň.',
            ),

            const SizedBox(height: 10),
            _StepRow(index: 4, text: 'Imodan size giriş kody beriler.'),

            const SizedBox(height: 10),
            _StepRow(
              index: 5,
              text: 'Giriş koduny ýazyp programma goşulyp bilersiňiz.',
            ),

            const SizedBox(height: 28),
            const Text(
              'Töleg etmek we sorag-jogap üçin:',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: AppColors.textPrimary,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              '(Telefon belginiň işleýän wagty 9:00 - dan 18:00 - a çenli)',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: AppColors.textPrimary,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 10),

            _TariffCard(line: SubscriptionPaymentConstants.adminPhoneDisplay),
          ],
        ),
      ),
    );
  }
}

class _TariffList extends StatelessWidget {
  const _TariffList({required this.lines});

  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < lines.length; i++) ...[
          if (i != 0) const SizedBox(height: 12),
          _TariffCard(line: lines[i]),
        ],
      ],
    );
  }
}

class _TariffCard extends StatelessWidget {
  const _TariffCard({required this.line});

  final String line;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: SelectableText(
        line,
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 16,
          color: AppColors.textPrimary,
          height: 1.35,
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.index, required this.text});

  final int index;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            '$index',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
