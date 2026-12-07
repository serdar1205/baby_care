part of 'auth_bloc.dart';

sealed class AuthEvent {
  List<Object?> get props => [];
}

final class RegisterEvent extends AuthEvent {
  final RegisterRequest request;

  RegisterEvent({required this.request});

  @override
  List<Object?> get props => [request];
}

final class LogInEvent extends AuthEvent {
  final LoginRequest params;

  LogInEvent(this.params);

  @override
  List<Object?> get props => [params];
}

final class RequestOtpEvent extends AuthEvent {
  final String phone;

  RequestOtpEvent(this.phone);

  @override
  List<Object?> get props => [phone];
}

final class VerifyOtpEvent extends AuthEvent {
  final String phone;
  final String code;

  VerifyOtpEvent({required this.phone, required this.code});

  @override
  List<Object?> get props => [phone, code];
}

final class LogOutEvent extends AuthEvent {}

final class CheckAuthEvent extends AuthEvent {}

final class InitialEvent extends AuthEvent {}
