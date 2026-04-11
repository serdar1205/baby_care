part of 'subscription_card_checkout_cubit.dart';

sealed class SubscriptionCardCheckoutState {
  const SubscriptionCardCheckoutState();
}

final class SubscriptionCardCheckoutInitial
    extends SubscriptionCardCheckoutState {
  const SubscriptionCardCheckoutInitial();
}

final class SubscriptionCardCheckoutLoading
    extends SubscriptionCardCheckoutState {
  const SubscriptionCardCheckoutLoading();
}

final class SubscriptionCardCheckoutReady
    extends SubscriptionCardCheckoutState {
  const SubscriptionCardCheckoutReady(this.checkoutUri);

  final Uri checkoutUri;
}

final class SubscriptionCardCheckoutFailure
    extends SubscriptionCardCheckoutState {
  const SubscriptionCardCheckoutFailure(this.message);

  final String message;
}
