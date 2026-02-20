import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/constants/strings/endpoints.dart';
import 'package:baby_care/core/network/dio_client.dart';
import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/core/result/dio_error_mapper.dart';
import 'package:baby_care/core/storage/secure_storage.dart';
import 'package:dio/dio.dart';

import 'models/register_request.dart';

class AuthRemoteDataSource {
  final DioClient client;

  AuthRemoteDataSource(this.client);

  Future<ApiResult<void>> register(RegisterRequest request) async {
    try {
  final response =    await client.dio.post(
       ApiEndpoints.register,
        data: request.toJson(),
      );

  final token = response.data['data']['token'];


  await locator<SecureStorage>().saveTokens(
    accessToken: token,
    refreshToken: '',
  );

  return ApiResult.success(response.data);
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (e) {
      return  ApiResult.failure(
        ApiError(
          message: 'Unknown error',
          type: ApiErrorType.unknown,
        ),
      );
    }
  }
  Future<ApiResult<void>> login(LoginRequest request) async {
    try {
      final response =   await client.dio.post(
        ApiEndpoints.login,
        data: request.toJson(),
      );

      final token = response.data['data']['token'];


      await locator<SecureStorage>().saveTokens(
        accessToken: token,
        refreshToken: '',
      );

      return  ApiResult.success(null);
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (e) {
      return  ApiResult.failure(
        ApiError(
          message: 'Unknown error',
          type: ApiErrorType.unknown,
        ),
      );
    }
  }
}
