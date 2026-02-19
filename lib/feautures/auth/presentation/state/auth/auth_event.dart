part of 'auth_bloc.dart';

sealed class AuthEvent {
  @override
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

final class LogOutEvent extends AuthEvent {}

final class CheckAuthEvent extends AuthEvent {}

final class InitialEvent extends AuthEvent {}
