part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {}

final class AuthLoading extends AuthState {}

final class Authenticated extends AuthState {}

final class AuthConnectionError extends AuthState {}

final class AuthFailure extends AuthState {
  final ApiErrorType? errorType;
  final String message;

  AuthFailure({this.errorType, this.message = ''});

  @override
  List<Object?> get props => [errorType, message];
}
