import 'package:baby_care/core/constants/strings/endpoints.dart';
import 'package:baby_care/core/network/dio_client.dart';
import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/core/result/dio_error_mapper.dart';
import 'package:dio/dio.dart';

import 'models/app_version_dto.dart';

class AppVersionApi {
  AppVersionApi(this.client);

  final DioClient client;

  Future<ApiResult<AppVersionInfo>> check({
    required String platform,
    required String version,
  }) async {
    try {
      final response = await client.dio.get(
        ApiEndpoints.appVersion,
        queryParameters: {'platform': platform, 'version': version},
      );
      final data = response.data;
      if (data is! Map<String, dynamic>) {
        return ApiResult.failure(
          ApiError(message: 'Invalid response', type: ApiErrorType.unknown),
        );
      }
      return ApiResult.success(AppVersionInfo.fromJson(data));
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (_) {
      return ApiResult.failure(
        ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }
}
