import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_checkout_session.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_payment_gateway.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_payment_repository.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_payment_status.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_plan.dart';
import 'package:baby_care/features/subscriprion/presentation/state/subscription_card_checkout/subscription_card_checkout_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SubscriptionCardCheckoutCubit polling', () {
    test('stops immediately on success status', () async {
      final repo = _FakeSubscriptionPaymentRepository(
        pollResponses: [
          ApiResult.success(
            const SubscriptionPaymentStatusResult(
              status: SubscriptionPaymentStatus.success,
              message: 'Salam! Töleg kabul edildi',
            ),
          ),
        ],
      );
      final cubit = SubscriptionCardCheckoutCubit(repo);
      final emitted = <SubscriptionCardCheckoutState>[];
      final sub = cubit.stream.listen(emitted.add);

      await cubit.pollPaymentStatus(
        paymentId: 10,
        maxAttempts: 5,
        interval: Duration.zero,
      );
      await Future<void>.delayed(Duration.zero);

      expect(repo.pollCalls, 1);
      final resolved = emitted
          .whereType<SubscriptionCardCheckoutStatusResolved>();
      expect(resolved, isNotEmpty);
      expect(resolved.last.status, SubscriptionPaymentStatus.success);
      expect(resolved.last.message, 'Salam! Töleg kabul edildi');

      await sub.cancel();
      await cubit.close();
    });

    test('keeps polling pending until exhausted', () async {
      final repo = _FakeSubscriptionPaymentRepository(
        pollResponses: [
          ApiResult.success(
            const SubscriptionPaymentStatusResult(
              status: SubscriptionPaymentStatus.pending,
            ),
          ),
          ApiResult.success(
            const SubscriptionPaymentStatusResult(
              status: SubscriptionPaymentStatus.pending,
            ),
          ),
          ApiResult.success(
            const SubscriptionPaymentStatusResult(
              status: SubscriptionPaymentStatus.pending,
            ),
          ),
        ],
      );
      final cubit = SubscriptionCardCheckoutCubit(repo);
      final emitted = <SubscriptionCardCheckoutState>[];
      final sub = cubit.stream.listen(emitted.add);

      await cubit.pollPaymentStatus(
        paymentId: 10,
        maxAttempts: 3,
        interval: Duration.zero,
      );
      await Future<void>.delayed(Duration.zero);

      expect(repo.pollCalls, 3);
      expect(
        emitted.whereType<SubscriptionCardCheckoutStatusPolling>().length,
        3,
      );
      expect(
        emitted.whereType<SubscriptionCardCheckoutStatusResolved>().last.status,
        SubscriptionPaymentStatus.pending,
      );

      await sub.cancel();
      await cubit.close();
    });
  });
}

class _FakeSubscriptionPaymentRepository
    implements SubscriptionPaymentRepository {
  _FakeSubscriptionPaymentRepository({
    required this.pollResponses,
    ApiResult<SubscriptionCheckoutSession>? checkoutResult,
  }) : checkoutResult =
           checkoutResult ??
           ApiResult.success(
             SubscriptionCheckoutSession(
               checkoutUri: Uri(scheme: 'https', host: 'example.com'),
               paymentId: 1,
             ),
           );

  final List<ApiResult<SubscriptionPaymentStatusResult>> pollResponses;
  final ApiResult<SubscriptionCheckoutSession> checkoutResult;
  int pollCalls = 0;

  @override
  Future<ApiResult<SubscriptionPaymentStatusResult>> checkPaymentStatus({
    required int paymentId,
  }) async {
    final index = pollCalls;
    pollCalls++;
    if (index >= pollResponses.length) {
      return ApiResult.success(
        const SubscriptionPaymentStatusResult(
          status: SubscriptionPaymentStatus.pending,
        ),
      );
    }
    return pollResponses[index];
  }

  @override
  Future<ApiResult<List<SubscriptionPlan>>> getSubscriptionPlans() async {
    return ApiResult.success(<SubscriptionPlan>[]);
  }

  @override
  Future<ApiResult<SubscriptionCheckoutSession>> initiateCardPayment({
    required int planId,
    required SubscriptionPaymentGateway gateway,
  }) async {
    return checkoutResult;
  }

  @override
  Future<ApiResult<String>> redeemPromoCode({required String code}) async {
    return ApiResult.success('ok');
  }
}
