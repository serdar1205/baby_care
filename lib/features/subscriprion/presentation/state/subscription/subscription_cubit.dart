import 'package:baby_care/features/subscriprion/domain/subscription_payment_repository.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_plan.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'subscription_state.dart';

class SubscriptionCubit extends Cubit<SubscriptionState> {
  SubscriptionCubit(this._repository) : super(const SubscriptionIdle());

  final SubscriptionPaymentRepository _repository;

  Future<void> loadPlans() async {
    emit(const SubscriptionLoading());
    final result = await _repository.getSubscriptionPlans();

    if (result.isFailure) {
      debugPrint('Subscription plans request failed: ${result.error}');
      emit(
        SubscriptionFailure(
          message: result.error?.message ?? 'Failed to load subscription plans',
        ),
      );
      return;
    }

    final plans =
        (result.data ?? const <SubscriptionPlan>[])
            .where((plan) => plan.isActive)
            .toList(growable: false)
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    emit(SubscriptionSuccess(plans: plans));
  }
}
