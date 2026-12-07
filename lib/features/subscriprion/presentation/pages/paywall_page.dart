import 'package:baby_care/core/ui/restart_widget.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/features/auth/presentation/state/auth/auth_bloc.dart';
import 'package:baby_care/features/profile/presentation/state/profile_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Shows the paywall as a modal bottom sheet when a non-subscribed user
/// tries to access gated content. No navigation; user can dismiss or tap
/// Register to go to the register flow.
Future<void> showPaywallBottomSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _PaywallBottomSheet(),
  );
}

Future<bool> canAccessSubscribedContent(BuildContext context) async {
  final authState = context.read<AuthBloc>().state;
  if (authState is! Authenticated) return false;

  final profileCubit = context.read<ProfileCubit>();

  // If already loaded, use cached state immediately
  final current = profileCubit.state;
  if (current is ProfileLoaded) {
    return current.user.isSubscribed;
  }

  // Not loaded yet — trigger refresh and wait for a definitive state
  profileCubit.refresh();

  final nextState = await profileCubit.stream.firstWhere(
    (s) => s is ProfileLoaded || s is ProfileError,
  );

  if (!context.mounted) return false;
  if (nextState is ProfileLoaded) return nextState.user.isSubscribed;
  return false;
}

class _PaywallBottomSheet extends StatelessWidget {
  const _PaywallBottomSheet();

  Future<void> _handleExpiredPressed(BuildContext context) async {
    // Capture cubits BEFORE any async gap, while context is still valid.
    final profileCubit = context.read<ProfileCubit>();

    Navigator.of(context).pop();

    await context.push(AppRoutes.subscriptionPayment);

    // After an await, the widget may be gone — always guard with mounted.
    if (!context.mounted) return;

    await profileCubit.refresh();

    final profileState = profileCubit.state;
    if (profileState is ProfileLoaded && profileState.user.isSubscribed) {
      if (!context.mounted) return;
      RestartWidget.restartApp(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authState = context.read<AuthBloc>().state;
    final profileState = context.read<ProfileCubit>().state;
    final isAuthenticated = authState is Authenticated;
    final isLoaded = profileState is ProfileLoaded;
    final isSubscribed = isLoaded && (profileState).user.isSubscribed;

    // Authenticated but profile not yet loaded — treat as expired, not unauthenticated
    final isExpired = isAuthenticated && (!isLoaded || !isSubscribed);

    final String title = isExpired
        ? l10n.paywall_title_subscription_expired
        : l10n.subscription_title;

    final String buttonText = l10n.fill_information;
    // isExpired
    //     ? l10n.paywall_button_subscribe
    //     : l10n.auth_register;

    final VoidCallback onPressed = isExpired
        ? () => _handleExpiredPressed(context)
        : () {
            Navigator.of(context).pop();
            context.push(AppRoutes.login);
          };

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: 24 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textHint,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.paywall_message,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  disabledBackgroundColor: AppColors.buttonDisabled,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  buttonText,
                  style: const TextStyle(
                    color: AppColors.textOnPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
