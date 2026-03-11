import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/features/profile/presentation/state/profile_cubit.dart';
import 'package:baby_care/core/ui/widgets/shimmer_skeleton.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:baby_care/l10n/error_message_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UserDetailsPage extends StatelessWidget {
  const UserDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (_) => locator<ProfileCubit>()..load(),
      child: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (state is ProfileError) {
            final l10n = AppLocalizations.of(context)!;
            final msg = state.errorType != null
                ? l10n.errorForType(state.errorType)
                : l10n.error_load_profile;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(msg)));
          }
        },
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () async {
              context.read<ProfileCubit>().load();
            },
            child: Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(title: Text(l10n.user_page_title)),
              body: _body(context, state),
            ),
          );
        },
      ),
    );
  }

  Widget _body(BuildContext context, ProfileState state) {
    if (state is ProfileLoading || state is ProfileInitial) {
      return const ShimmerProfilePlaceholder();
    }

    if (state is ProfileLoaded) {
      final u = state.user;
      final l10n = AppLocalizations.of(context)!;

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card(
            children: [
              _InfoRow(l10n.user_full_name, u.fullName ?? l10n.user_dash),
              _InfoRow(l10n.user_phone, u.phone ?? l10n.user_dash),
              _InfoRow(l10n.user_email, u.email ?? l10n.user_dash),
              _InfoRow(l10n.user_address, u.location ?? l10n.user_dash),
              _InfoRow(l10n.field_age, u.age?.toString() ?? l10n.user_dash),
              _InfoRow(
                l10n.user_children,
                u.childrenCount?.toString() ?? l10n.user_dash,
              ),
              _InfoRow(
                l10n.user_youngest_age,
                u.youngestChildAgeMonths != null
                    ? '${u.youngestChildAgeMonths}'
                    : l10n.user_dash,
              ),
              _InfoRow(l10n.user_gender, _genderText(l10n, u.gender)),
              if( u.gender == 'female')
              _InfoRow(
                l10n.user_pregnant,
                u.isPregnant == null
                    ? l10n.user_dash
                    : (u.isPregnant! ? l10n.field_yes : l10n.field_no),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // SizedBox(
          //   height: 48,
          //   width: double.infinity,
          //   child: OutlinedButton(
          //     onPressed: () {
          //       // TODO: change password page
          //     },
          //     child: const Text('Сменить пароль'),
          //   ),
          // ),
        ],
      );
    }

    if (state is ProfileError) {
      final l10n = AppLocalizations.of(context)!;
      final text = state.errorType != null
          ? l10n.errorForType(state.errorType)
          : l10n.error_load_profile;
      return Center(child: Text(text));
    }

    return const SizedBox.shrink();
  }

  static String _genderText(AppLocalizations l10n, String? gender) {
    switch (gender) {
      case 'male':
        return l10n.field_male;
      case 'female':
        return l10n.field_female;
      default:
        return l10n.user_dash;
    }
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
