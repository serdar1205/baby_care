import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/features/auth/presentation/state/auth/auth_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

void goAfterOtpAuth(BuildContext context, Authenticated state) {
  if (state.isNew) {
    context.go(AppRoutes.register);
    return;
  }
  context.go(AppRoutes.home);
}
