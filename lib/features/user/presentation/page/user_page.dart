import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/features/profile/presentation/state/profile_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UserDetailsPage extends StatelessWidget {
  const UserDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => locator<ProfileCubit>()..load(),
      child: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {

          if (state is ProfileError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () async{

              context.read<ProfileCubit>().load();

            },
            child: Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                title: const Text('Пользователь'),
              ),
              body: _body(state),
            ),
          );
        },
      ),
    );
  }

  Widget _body(ProfileState state) {
    if (state is ProfileLoading || state is ProfileInitial) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is ProfileLoaded) {
      final u = state.user;

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card(
            children: [
              _InfoRow('ФИО', u.fullName ?? '—'),
              _InfoRow('Телефон', u.phone ?? '—'),
              _InfoRow('Email', u.email ?? '—'),
              _InfoRow('Адрес', u.location ?? '—'),
              _InfoRow('Возраст', u.age?.toString() ?? '—'),
              _InfoRow('Дети', u.childrenCount?.toString() ?? '—'),
              _InfoRow(
                'Возраст младшего',
                u.youngestChildAgeMonths != null ? '${u.youngestChildAgeMonths} мес.' : '—',
              ),
              _InfoRow('Пол', _genderText(u.gender)),
              _InfoRow('Беременна', u.isPregnant == null ? '—' : (u.isPregnant! ? 'Да' : 'Нет')),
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
      return Center(child: Text(state.message));
    }

    return const SizedBox.shrink();
  }

  static String _genderText(String? gender) {
    switch (gender) {
      case 'male':
        return 'Мужской';
      case 'female':
        return 'Женский';
      default:
        return '—';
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

