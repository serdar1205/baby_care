/// Contact shown on the bank-transfer payment screen.
abstract final class SubscriptionPaymentConstants {
  SubscriptionPaymentConstants._();

  /// Profile ids (from `/profile`) that never see subscriptions or payments
  /// and get every piece of content unlocked in the UI.
  static const Set<int> paymentExemptUserIds = {8018};

  /// Local (8-digit, without +993) phone numbers that never see
  /// subscriptions or payments. Used for the App Store review account,
  /// which signs in with a fixed OTP issued by the backend.
  static const Set<String> paymentExemptLocalPhones = {'61138385'};

  static const String _countryCode = '993';

  /// True when [phone] (any formatting, with or without +993) is exempt.
  static bool isPaymentExemptPhone(String? phone) {
    if (phone == null) return false;
    var digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 8 && digits.startsWith(_countryCode)) {
      digits = digits.substring(_countryCode.length);
    }
    return paymentExemptLocalPhones.contains(digits);
  }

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
