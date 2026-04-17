enum SubscriptionPaymentStatus { success, pending, failed }

extension SubscriptionPaymentStatusX on SubscriptionPaymentStatus {
  static SubscriptionPaymentStatus? fromApiValue(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'success':
        return SubscriptionPaymentStatus.success;
      case 'pending':
        return SubscriptionPaymentStatus.pending;
      case 'failed':
        return SubscriptionPaymentStatus.failed;
      default:
        return null;
    }
  }
}
