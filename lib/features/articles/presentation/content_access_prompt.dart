import 'package:baby_care/features/auth/presentation/state/auth/auth_bloc.dart';
import 'package:baby_care/features/auth/presentation/widgets/login_bottom_sheet.dart';
import 'package:baby_care/features/subscriprion/presentation/pages/paywall_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Guest sees login. A signed-in user without a subscription sees the paywall.
void showBlockedContentPrompt(BuildContext context) {
  final isGuest = context.read<AuthBloc>().state is! Authenticated;
  if (isGuest) {
    showLoginBottomSheet(context);
    return;
  }
  showPaywallBottomSheet(context);
}
