part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {}

final class AuthLoading extends AuthState {}

final class Authenticated extends AuthState {
  Authenticated({this.isNew = false});

  final bool isNew;

  @override
  List<Object?> get props => [isNew];
}

final class OtpSent extends AuthState {
  final String phone;
  final String delivery;
  final String? deliveryMessage;

  OtpSent({required this.phone, required this.delivery, this.deliveryMessage});

  bool get isManual => delivery == 'manual';

  @override
  List<Object?> get props => [phone, delivery, deliveryMessage];
}

final class AuthConnectionError extends AuthState {}

final class AuthFailure extends AuthState {
  final ApiErrorType? errorType;
  final String message;

  AuthFailure({this.errorType, this.message = ''});

  @override
  List<Object?> get props => [errorType, message];
}
