import 'dart:developer' as developer;

import 'package:baby_care/features/subscriprion/domain/subscription_checkout_session.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_payment_gateway.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_payment_repository.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_payment_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'subscription_card_checkout_state.dart';

class SubscriptionCardCheckoutCubit
    extends Cubit<SubscriptionCardCheckoutState> {
  SubscriptionCardCheckoutCubit(this._repository)
    : super(const SubscriptionCardCheckoutInitial());

  static const int _defaultPollingAttempts = 5;
  static const Duration _defaultPollingInterval = Duration(seconds: 2);

  final SubscriptionPaymentRepository _repository;

  Future<void> requestCheckoutUrl({
    required int planId,
    required SubscriptionPaymentGateway gateway,
  }) async {
    emit(const SubscriptionCardCheckoutCheckoutLoading());
    final result = await _repository.initiateCardPayment(
      planId: planId,
      gateway: gateway,
    );
    if (result.isSuccess && result.data != null) {
      emit(SubscriptionCardCheckoutReady(result.data!));
      return;
    }
    developer.log(
      'Card checkout URL request failed',
      name: 'SubscriptionCardCheckoutCubit',
      error: result.error,
    );
    emit(
      SubscriptionCardCheckoutFailure(result.error?.message ?? 'Unknown error'),
    );
  }

  Future<void> pollPaymentStatus({
    required int paymentId,
    int maxAttempts = _defaultPollingAttempts,
    Duration interval = _defaultPollingInterval,
  }) async {
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      emit(
        SubscriptionCardCheckoutStatusPolling(
          attempt: attempt,
          maxAttempts: maxAttempts,
        ),
      );
      final result = await _repository.checkPaymentStatus(paymentId: paymentId);
      if (result.isSuccess && result.data != null) {
        final snapshot = result.data!;
        if (snapshot.status == SubscriptionPaymentStatus.pending &&
            attempt < maxAttempts) {
          await Future<void>.delayed(interval);
          continue;
        }
        emit(
          SubscriptionCardCheckoutStatusResolved(
            snapshot.status,
            message: snapshot.message,
          ),
        );
        return;
      }

      developer.log(
        'Payment status polling failed',
        name: 'SubscriptionCardCheckoutCubit',
        error: result.error,
      );
      emit(
        SubscriptionCardCheckoutFailure(
          result.error?.message ?? 'Unknown error',
        ),
      );
      return;
    }

    emit(
      const SubscriptionCardCheckoutStatusResolved(
        SubscriptionPaymentStatus.pending,
      ),
    );
  }

  Future<void> redeemPromoCode({required String code}) async {
    emit(const SubscriptionPromoRedeemLoading());
    final result = await _repository.redeemPromoCode(code: code.trim());
    if (result.isSuccess) {
      emit(SubscriptionPromoRedeemSuccess(result.data?.trim() ?? ''));
      return;
    }
    developer.log(
      'Promo code redeem failed',
      name: 'SubscriptionCardCheckoutCubit',
      error: result.error,
    );
    emit(
      SubscriptionPromoRedeemFailure(result.error?.message ?? 'Unknown error'),
    );
  }

  void reset() => emit(const SubscriptionCardCheckoutInitial());
}
