import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_plan.dart';

/// Loads a hosted checkout page URL for in-app card payment.
abstract interface class SubscriptionPaymentRepository {
  Future<ApiResult<Uri>> initiateCardPayment({required int planId});
  Future<ApiResult<List<SubscriptionPlan>>> getSubscriptionPlans();
}
