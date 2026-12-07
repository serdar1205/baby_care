import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/constants/strings/endpoints.dart';
import 'package:baby_care/core/network/auth_tokens.dart';
import 'package:baby_care/core/network/dio_client.dart';
import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/core/result/dio_error_mapper.dart';
import 'package:baby_care/core/storage/secure_storage.dart';
import 'package:dio/dio.dart';

import 'models/otp_models.dart';
import 'models/register_request.dart';

class AuthRemoteDataSource {
  final DioClient client;

  AuthRemoteDataSource(this.client);

  Future<ApiResult<void>> register(RegisterRequest request) async {
    try {
      final response = await client.dio.post(
        ApiEndpoints.register,
        data: request.toJson(),
      );

      final persisted = await _persistAuthTokens(response.data);
      if (!persisted) {
        return ApiResult.failure(
          ApiError(
            message: 'Invalid auth response',
            type: ApiErrorType.unknown,
          ),
        );
      }

      return ApiResult.success(null);
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (e) {
      return ApiResult.failure(
        ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  Future<ApiResult<void>> login(LoginRequest request) async {
    try {
      final response = await client.dio.post(
        ApiEndpoints.login,
        data: request.toJson(),
      );

      final persisted = await _persistAuthTokens(response.data);
      if (!persisted) {
        return ApiResult.failure(
          ApiError(
            message: 'Invalid auth response',
            type: ApiErrorType.unknown,
          ),
        );
      }

      return ApiResult.success(null);
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (e) {
      return ApiResult.failure(
        ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  Future<ApiResult<OtpRequestResult>> requestOtp(String phone) async {
    try {
      final response = await client.dio.post(
        ApiEndpoints.requestOtp,
        data: {'phone': phone},
      );
      final data = response.data;
      if (data is! Map<String, dynamic>) {
        return ApiResult.failure(
          ApiError(
            message: 'Invalid auth response',
            type: ApiErrorType.unknown,
          ),
        );
      }
      return ApiResult.success(OtpRequestResult.fromJson(data));
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (_) {
      return ApiResult.failure(
        ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  Future<ApiResult<VerifyOtpResult>> verifyOtp({
    required String phone,
    required String code,
  }) async {
    try {
      final response = await client.dio.post(
        ApiEndpoints.verifyOtp,
        data: {'phone': phone, 'code': code},
      );

      final persisted = await _persistAuthTokens(response.data);
      if (!persisted) {
        return ApiResult.failure(
          ApiError(
            message: 'Invalid auth response',
            type: ApiErrorType.unknown,
          ),
        );
      }

      return ApiResult.success(VerifyOtpResult.fromResponse(response.data));
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (_) {
      return ApiResult.failure(
        ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  Future<bool> _persistAuthTokens(dynamic responseData) async {
    final tokens = AuthTokens.tryParse(responseData);
    if (tokens == null) return false;

    await locator<SecureStorage>().saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    );
    return true;
  }
}
