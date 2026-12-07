enum SubscriptionPaymentStatus { success, pending, failed }

/// Outcome of a payment status check, including the admin text from `message`.
class SubscriptionPaymentStatusResult {
  const SubscriptionPaymentStatusResult({required this.status, this.message});

  final SubscriptionPaymentStatus status;
  final String? message;
}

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
