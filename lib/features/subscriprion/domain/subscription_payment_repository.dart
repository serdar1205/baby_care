import 'package:baby_care/core/result/api_result.dart';

/// Loads a hosted checkout page URL for in-app card payment.
abstract interface class SubscriptionPaymentRepository {
  Future<ApiResult<Uri>> getCardCheckoutUrl();
}
