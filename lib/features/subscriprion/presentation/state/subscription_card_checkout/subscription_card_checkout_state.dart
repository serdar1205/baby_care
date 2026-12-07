part of 'subscription_card_checkout_cubit.dart';

sealed class SubscriptionCardCheckoutState {
  const SubscriptionCardCheckoutState();
}

final class SubscriptionCardCheckoutInitial
    extends SubscriptionCardCheckoutState {
  const SubscriptionCardCheckoutInitial();
}

final class SubscriptionCardCheckoutCheckoutLoading
    extends SubscriptionCardCheckoutState {
  const SubscriptionCardCheckoutCheckoutLoading();
}

final class SubscriptionCardCheckoutReady
    extends SubscriptionCardCheckoutState {
  const SubscriptionCardCheckoutReady(this.session);

  final SubscriptionCheckoutSession session;
}

final class SubscriptionCardCheckoutStatusPolling
    extends SubscriptionCardCheckoutState {
  const SubscriptionCardCheckoutStatusPolling({
    required this.attempt,
    required this.maxAttempts,
  });

  final int attempt;
  final int maxAttempts;
}

final class SubscriptionCardCheckoutStatusResolved
    extends SubscriptionCardCheckoutState {
  const SubscriptionCardCheckoutStatusResolved(this.status, {this.message});

  final SubscriptionPaymentStatus status;

  /// Admin text from the payment status response. Present on success.
  final String? message;
}

final class SubscriptionCardCheckoutFailure
    extends SubscriptionCardCheckoutState {
  const SubscriptionCardCheckoutFailure(this.message);

  final String message;
}

final class SubscriptionPromoRedeemLoading
    extends SubscriptionCardCheckoutState {
  const SubscriptionPromoRedeemLoading();
}

final class SubscriptionPromoRedeemSuccess
    extends SubscriptionCardCheckoutState {
  const SubscriptionPromoRedeemSuccess(this.message);

  final String message;
}

final class SubscriptionPromoRedeemFailure
    extends SubscriptionCardCheckoutState {
  const SubscriptionPromoRedeemFailure(this.message);

  final String message;
}
