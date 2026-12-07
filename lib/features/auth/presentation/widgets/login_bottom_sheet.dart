import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/features/auth/presentation/state/auth/auth_bloc.dart';
import 'package:baby_care/features/auth/presentation/widgets/login_phone_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<void> showLoginBottomSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: const LoginBottomSheet(),
    ),
  );
}

/// Returns true when the user is a guest and the login sheet was shown.
bool promptLoginIfGuest(BuildContext context) {
  if (context.read<AuthBloc>().state is Authenticated) return false;
  showLoginBottomSheet(context);
  return true;
}

class LoginBottomSheet extends StatelessWidget {
  const LoginBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 16,
        bottom: 24 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: const SingleChildScrollView(
        child: LoginPhoneForm(inBottomSheet: true),
      ),
    );
  }
}
