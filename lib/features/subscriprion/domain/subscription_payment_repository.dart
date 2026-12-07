import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_checkout_session.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_payment_gateway.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_payment_status.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_plan.dart';

/// Loads a hosted checkout page URL for in-app card payment.
abstract interface class SubscriptionPaymentRepository {
  Future<ApiResult<SubscriptionCheckoutSession>> initiateCardPayment({
    required int planId,
    required SubscriptionPaymentGateway gateway,
  });
  Future<ApiResult<SubscriptionPaymentStatusResult>> checkPaymentStatus({
    required int paymentId,
  });
  Future<ApiResult<String>> redeemPromoCode({required String code});
  Future<ApiResult<List<SubscriptionPlan>>> getSubscriptionPlans();
}
