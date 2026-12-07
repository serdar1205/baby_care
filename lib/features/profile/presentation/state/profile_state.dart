part of 'profile_cubit.dart';

sealed class ProfileState {
  const ProfileState();

  List<Object?> get props => [];
}

final class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileLoaded extends ProfileState {
  final UserModel user;
  final bool isUpdating;

  const ProfileLoaded(this.user, {this.isUpdating = false});

  @override
  List<Object?> get props => [user, isUpdating];
}

final class ProfileError extends ProfileState {
  final ApiErrorType? errorType;

  const ProfileError(this.errorType);

  @override
  List<Object?> get props => [errorType];
}
