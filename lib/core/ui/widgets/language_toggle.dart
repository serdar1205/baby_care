import 'package:baby_care/core/states/language_cubit.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Compact RU / TM language switcher.
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({
    super.key,
    this.busy = false,
    this.onChanged,
    this.compact = false,
  });

  final bool busy;
  final ValueChanged<AppLanguage>? onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selected = context.watch<LanguageCubit>().currentLanguage;

    Future<void> select(AppLanguage language) async {
      if (busy || selected == language) return;
      if (onChanged != null) {
        onChanged!(language);
        return;
      }
      await context.read<LanguageCubit>().setLanguage(language);
    }

    final russian = _Chip(
      label: compact ? l10n.locale_ru : l10n.language_russian,
      selected: selected == AppLanguage.russian,
      enabled: !busy,
      onTap: () => select(AppLanguage.russian),
    );
    final turkmen = _Chip(
      label: compact ? l10n.locale_tm : l10n.language_turkmen,
      selected: selected == AppLanguage.turkmen,
      enabled: !busy,
      onTap: () => select(AppLanguage.turkmen),
    );

    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [russian, const SizedBox(width: 6), turkmen],
      );
    }

    return Row(
      children: [
        Expanded(child: russian),
        const SizedBox(width: 8),
        Expanded(child: turkmen),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.bannerBackground,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: compactHeight,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: selected ? AppColors.textOnPrimary : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  static const double compactHeight = 36;
}
