part of 'subscription_cubit.dart';

@immutable
sealed class SubscriptionState {
  const SubscriptionState();
}

final class SubscriptionIdle extends SubscriptionState {
  const SubscriptionIdle();
}

final class SubscriptionLoading extends SubscriptionState {
  const SubscriptionLoading();
}

final class SubscriptionSuccess extends SubscriptionState {
  const SubscriptionSuccess({required this.plans});

  final List<SubscriptionPlan> plans;
}

final class SubscriptionFailure extends SubscriptionState {
  const SubscriptionFailure({required this.message});

  final String message;
}
