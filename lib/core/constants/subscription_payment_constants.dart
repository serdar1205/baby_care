/// Contact shown on the bank-transfer payment screen.
abstract final class SubscriptionPaymentConstants {
  SubscriptionPaymentConstants._();

  /// Profile ids (from `/profile`) that never see subscriptions or payments
  /// and get every piece of content unlocked in the UI.
  static const Set<int> paymentExemptUserIds = {8018};

  static const String adminPhoneDisplay = '+99371190774';

  static final Uri adminPhoneDialUri = Uri.parse('tel:+99371190774');

  /// Phone-transfer subscription options (duration in months, price in TMT).
  static const List<BankTransferTariff> bankTransferTariffs = [
    BankTransferTariff(durationMonths: 1, priceTmt: 20),
    BankTransferTariff(durationMonths: 3, priceTmt: 50),
    BankTransferTariff(durationMonths: 6, priceTmt: 100),
  ];
}

/// One tariff row for the bank-transfer payment screen.
final class BankTransferTariff {
  const BankTransferTariff({
    required this.durationMonths,
    required this.priceTmt,
  });

  final int durationMonths;
  final int priceTmt;
}
