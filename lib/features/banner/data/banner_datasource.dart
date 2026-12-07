import 'package:baby_care/core/constants/strings/endpoints.dart';
import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/core/result/dio_error_mapper.dart';
import 'package:dio/dio.dart';

import 'banner_model.dart';

class BannerRemoteDataSource {
  final Dio dio;

  BannerRemoteDataSource(this.dio);

  Future<ApiResult<List<BannerModel>>> getBanners(String type) async {
    try {
      final res = await dio.get(ApiEndpoints.banners(type));

      final data = res.data;
      final list =
          (data is Map<String, dynamic> ? data['data'] : null)
              as List<dynamic>?;

      final banners = (list ?? [])
          .whereType<Map<String, dynamic>>()
          .map(BannerModel.fromJson)
          .toList();

      return ApiResult.success(banners);
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (_) {
      return ApiResult.failure(
        const ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }
}
