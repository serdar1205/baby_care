import 'package:baby_care/core/constants/strings/endpoints.dart';
import 'package:baby_care/core/network/dio_client.dart';
import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/core/result/dio_error_mapper.dart';
import 'package:dio/dio.dart';

import 'models/app_settings.dart';

class AppSettingsApi {
  AppSettingsApi(this.client);

  final DioClient client;

  Future<ApiResult<AppSettings>> fetch() async {
    try {
      final response = await client.dio.get(ApiEndpoints.appSettings);
      final data = response.data;
      if (data is! Map<String, dynamic>) {
        return ApiResult.failure(
          const ApiError(
            message: 'Invalid response',
            type: ApiErrorType.unknown,
          ),
        );
      }
      return ApiResult.success(AppSettings.fromJson(data));
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (_) {
      return ApiResult.failure(
        const ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }
}
