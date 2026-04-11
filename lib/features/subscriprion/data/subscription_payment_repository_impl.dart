import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/features/subscriprion/data/subscription_payment_api.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_payment_repository.dart';

class SubscriptionPaymentRepositoryImpl
    implements SubscriptionPaymentRepository {
  SubscriptionPaymentRepositoryImpl(this._api);

  final SubscriptionPaymentApi _api;

  @override
  Future<ApiResult<Uri>> getCardCheckoutUrl() => _api.fetchCardCheckoutUrl();
}
