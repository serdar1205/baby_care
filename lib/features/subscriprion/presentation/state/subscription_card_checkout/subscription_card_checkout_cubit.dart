import 'dart:developer' as developer;

import 'package:baby_care/features/subscriprion/domain/subscription_payment_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'subscription_card_checkout_state.dart';

class SubscriptionCardCheckoutCubit
    extends Cubit<SubscriptionCardCheckoutState> {
  SubscriptionCardCheckoutCubit(this._repository)
    : super(const SubscriptionCardCheckoutInitial());

  final SubscriptionPaymentRepository _repository;

  Future<void> requestCheckoutUrl({required int planId}) async {
    emit(const SubscriptionCardCheckoutLoading());
    final result = await _repository.initiateCardPayment(planId: planId);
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

  void reset() => emit(const SubscriptionCardCheckoutInitial());
}
