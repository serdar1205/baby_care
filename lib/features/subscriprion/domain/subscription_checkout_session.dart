class SubscriptionCheckoutSession {
  const SubscriptionCheckoutSession({
    required this.checkoutUri,
    required this.paymentId,
  });

  final Uri checkoutUri;
  final int paymentId;
}
