import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/core/storage/secure_storage.dart';
import 'package:baby_care/features/auth/data/auth_repository.dart';
import 'package:baby_care/features/auth/data/models/register_request.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'auth_event.dart';

part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repository;

  AuthBloc(this.repository) : super(AuthInitial()) {
    on<LogInEvent>(_onLogIn);
    on<RegisterEvent>(_onRegister);
    on<RequestOtpEvent>(_onRequestOtp);
    on<VerifyOtpEvent>(_onVerifyOtp);
    on<CheckAuthEvent>(_onCheckUser);
    on<LogOutEvent>(_logOut);
    on<InitialEvent>(_onInitialUser);
  }

  Future<void> _onLogIn(LogInEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());

    final result = await repository.login(
      event.params,
    ); // если у вас так же ApiResult

    if (!emit.isDone) {
      if (result.isSuccess) {
        emit(Authenticated());
      } else {
        final err = result.error;
        if (err?.type == ApiErrorType.network ||
            err?.type == ApiErrorType.timeout) {
          emit(AuthConnectionError());
        } else {
          emit(AuthFailure(errorType: err?.type, message: err?.message ?? ''));
        }
      }
    }
  }

  Future<void> _onRegister(RegisterEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());

    final result = await repository.register(event.request);

    if (!emit.isDone) {
      if (result.isSuccess) {
        emit(Authenticated());
      } else {
        final err = result.error;

        if (err?.type == ApiErrorType.network ||
            err?.type == ApiErrorType.timeout) {
          emit(AuthConnectionError());
        } else {
          emit(AuthFailure(errorType: err?.type, message: err?.message ?? ''));
        }
      }
    }
  }

  Future<void> _onRequestOtp(
    RequestOtpEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final result = await repository.requestOtp(event.phone);

    if (!emit.isDone) {
      if (result.isSuccess && result.data != null) {
        final otp = result.data!;
        emit(
          OtpSent(
            phone: event.phone,
            delivery: otp.delivery,
            deliveryMessage: otp.deliveryMessage,
          ),
        );
      } else {
        final err = result.error;
        if (err?.type == ApiErrorType.network ||
            err?.type == ApiErrorType.timeout) {
          emit(AuthConnectionError());
        } else {
          emit(AuthFailure(errorType: err?.type, message: err?.message ?? ''));
        }
      }
    }
  }

  Future<void> _onVerifyOtp(
    VerifyOtpEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final result = await repository.verifyOtp(
      phone: event.phone,
      code: event.code,
    );

    if (!emit.isDone) {
      if (result.isSuccess) {
        emit(Authenticated(isNew: result.data?.isNew ?? false));
      } else {
        final err = result.error;
        if (err?.type == ApiErrorType.network ||
            err?.type == ApiErrorType.timeout) {
          emit(AuthConnectionError());
        } else {
          emit(AuthFailure(errorType: err?.type, message: err?.message ?? ''));
        }
      }
    }
  }

  Future<void> _onCheckUser(
    CheckAuthEvent event,
    Emitter<AuthState> emit,
  ) async {
    final store = locator<SecureStorage>();

    final isTokenStored = await store.isTokenAvailable();

    if (isTokenStored) {
      emit(Authenticated());
    } else {
      emit(AuthInitial());
    }
  }

  Future<void> _onInitialUser(
    InitialEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthInitial());
  }

  Future<void> _logOut(LogOutEvent event, Emitter<AuthState> emit) async {
    final result = await repository.logout(); // если тоже ApiResult

    if (!emit.isDone) {
      if (result.isSuccess) {
        emit(AuthInitial());
      } else {
        emit(
          AuthFailure(
            errorType: result.error?.type,
            message: result.error?.message ?? '',
          ),
        );
      }
    }
  }
}
