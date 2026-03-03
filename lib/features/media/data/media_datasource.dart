import 'package:baby_care/core/constants/strings/endpoints.dart';
import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/core/result/dio_error_mapper.dart';
import 'package:dio/dio.dart';

import 'models/media_category_model.dart';

class MediaRemoteDataSource {
  final Dio dio;

  MediaRemoteDataSource(this.dio);

  Future<ApiResult<List<MediaCategoryModel>>> getMediaCategories(
    String type,
  ) async {
    try {
      final res = await dio.get(ApiEndpoints.mediaCategories(type));
      final data = res.data as Map<String, dynamic>?;
      final list = data?['data'] as List<dynamic>?;

      final categories = (list ?? [])
          .whereType<Map<String, dynamic>>()
          .map(MediaCategoryModel.fromJson)
          .toList();

      return ApiResult.success(categories);
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (_) {
      return ApiResult.failure(
        const ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }
}
