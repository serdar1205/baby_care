import 'package:flutter/foundation.dart';

/// Whether the app may show anything that sells subscriptions.
///
/// App Store Guideline 3.1.1 forbids selling digital content outside
/// In-App Purchase, so on iOS the app works as a reader app (3.1.3(a)):
/// users who subscribed on Android or the website get access after signing
/// in, and the app never shows prices, plans, payment methods or any hint of
/// where to buy.
abstract final class PaymentAvailability {
  PaymentAvailability._();

  /// False on iOS: hide all subscription purchase UI and payment routes.
  static bool get isPurchaseUiAllowed =>
      defaultTargetPlatform != TargetPlatform.iOS;
}
