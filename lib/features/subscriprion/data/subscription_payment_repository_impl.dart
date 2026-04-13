import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/features/subscriprion/data/subscription_payment_api.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_plan.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_payment_repository.dart';

class SubscriptionPaymentRepositoryImpl
    implements SubscriptionPaymentRepository {
  SubscriptionPaymentRepositoryImpl(this._api);

  final SubscriptionPaymentApi _api;

  @override
  Future<ApiResult<Uri>> initiateCardPayment({required int planId}) =>
      _api.initiateCardPayment(planId: planId);

  @override
  Future<ApiResult<List<SubscriptionPlan>>> getSubscriptionPlans() async {
    final result = await _api.fetchSubscriptionPlans();
    if (result.isFailure) {
      return ApiResult.failure(result.error!);
    }
    final plans = (result.data ?? const [])
        .map((dto) => dto.toDomain())
        .toList();
    return ApiResult.success(plans);
  }
}
