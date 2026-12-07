import 'package:baby_care/core/constants/strings/endpoints.dart';
import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/core/result/dio_error_mapper.dart';
import 'package:dio/dio.dart';

import 'models/media_category_model.dart';
import 'models/media_file_model.dart';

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

  Future<ApiResult<MediaFilesResponse>> getMediaFiles(
    int categoryMediaId, {
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final res = await dio.get(
        ApiEndpoints.mediaFiles(categoryMediaId, page: page, perPage: perPage),
      );
      final data = res.data as Map<String, dynamic>?;
      final list = data?['data'] as List<dynamic>?;
      final metaJson = data?['meta'] as Map<String, dynamic>?;

      final items = (list ?? [])
          .whereType<Map<String, dynamic>>()
          .map(MediaFileModel.fromJson)
          .toList();
      final meta = metaJson != null
          ? MediaFilesMeta.fromJson(metaJson)
          : const MediaFilesMeta(
              currentPage: 1,
              lastPage: 1,
              perPage: 15,
              total: 0,
            );

      return ApiResult.success(MediaFilesResponse(data: items, meta: meta));
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (_) {
      return ApiResult.failure(
        const ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  Future<ApiResult<MediaFileModel>> getMediaItem(int id) async {
    try {
      final res = await dio.get(ApiEndpoints.mediaItem(id));
      final data = res.data as Map<String, dynamic>?;
      final itemJson = data?['data'] as Map<String, dynamic>?;
      if (itemJson == null) {
        return ApiResult.failure(
          const ApiError(
            message: 'Invalid response',
            type: ApiErrorType.unknown,
          ),
        );
      }
      final item = MediaFileModel.fromJson(itemJson);
      return ApiResult.success(item);
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (_) {
      return ApiResult.failure(
        const ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  Future<ApiResult<List<MediaFileModel>>> getNewVideos() async {
    try {
      final res = await dio.get(ApiEndpoints.newVideos);
      final data = res.data as Map<String, dynamic>?;
      final list = data?['data'] as List<dynamic>?;

      final items = (list ?? [])
          .whereType<Map<String, dynamic>>()
          .map(MediaFileModel.fromJson)
          .toList();

      return ApiResult.success(items);
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (_) {
      return ApiResult.failure(
        const ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  Future<ApiResult<MediaLikeResponse>> toggleLike(int id) async {
    try {
      final res = await dio.post(ApiEndpoints.mediaFileLike(id));
      final data = res.data as Map<String, dynamic>?;
      if (data == null) {
        return ApiResult.failure(
          const ApiError(
            message: 'Invalid response',
            type: ApiErrorType.unknown,
          ),
        );
      }
      final response = MediaLikeResponse.fromJson(data);
      return ApiResult.success(response);
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (_) {
      return ApiResult.failure(
        const ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }
}
