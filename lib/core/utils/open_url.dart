import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

Future<bool> openAttachmentUrl(String url) {
  return launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}

/// Opens the subscription landing page inside the app.
///
/// The landing screen reloads the profile before it closes, so the previous
/// screen already has the new subscription when it appears.
Future<bool> openSubscriptionLanding(BuildContext context) async {
  await context.push(AppRoutes.subscriptionLanding);
  return true;
}
