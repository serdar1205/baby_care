import 'package:baby_care/core/constants/payment_availability.dart';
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
///
/// Returns false without opening anything where purchase UI is not allowed
/// (iOS, see [PaymentAvailability]).
Future<bool> openSubscriptionLanding(BuildContext context) async {
  if (!PaymentAvailability.isPurchaseUiAllowed) return false;
  await context.push(AppRoutes.subscriptionLanding);
  return true;
}
