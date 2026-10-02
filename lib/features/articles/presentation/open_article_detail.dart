import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/features/auth/presentation/state/auth/auth_bloc.dart';
import 'package:baby_care/features/subscriprion/presentation/pages/paywall_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Opens the article detail page. Guests stay on the current screen
/// and see the membership bottom sheet instead.
void openArticleDetail(
  BuildContext context, {
  required int id,
  String title = '',
}) {
  if (context.read<AuthBloc>().state is! Authenticated) {
    showPaywallBottomSheet(context);
    return;
  }

  final titleQuery = title.isEmpty
      ? ''
      : '?title=${Uri.encodeComponent(title)}';
  context.push('${AppRoutes.articles}/$id$titleQuery');
}
