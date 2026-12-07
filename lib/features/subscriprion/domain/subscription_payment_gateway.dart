enum SubscriptionPaymentGateway { rysgal, senagat, halk }

extension SubscriptionPaymentGatewayX on SubscriptionPaymentGateway {
  String get apiValue {
    switch (this) {
      case SubscriptionPaymentGateway.rysgal:
        return 'rysgal';
      case SubscriptionPaymentGateway.senagat:
        return 'senagat';
      case SubscriptionPaymentGateway.halk:
        return 'mpi';
    }
  }
}
