import 'package:baby_care/core/constants/strings/endpoints.dart';
import 'package:baby_care/core/network/content_access.dart';
import 'package:baby_care/core/network/dio_client.dart';
import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/core/result/dio_error_mapper.dart';
import 'package:dio/dio.dart';

import 'models/article_details_dto.dart';
import 'models/articles_page_result.dart';
import 'models/category_feed.dart';

class ArticlesApi {
  final DioClient client;

  ArticlesApi(this.client);

  Future<ApiResult<List<ArticleModel>>> getNewArticles() async {
    try {
      final response = await client.dio.get(ApiEndpoints.newArticles);
      final data = response.data as Map<String, dynamic>?;
      final list = data?['data'] as List<dynamic>?;
      final items = (list ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ArticleModel.fromJson)
          .toList();
      return ApiResult.success(items);
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (e) {
      return ApiResult.failure(
        ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  Future<ApiResult<List<ArticleModel>>> searchArticles(String query) async {
    try {
      final response = await client.dio.get(
        ApiEndpoints.articleSearch(query.trim()),
      );
      final data = response.data as Map<String, dynamic>?;
      final list = data?['data'] as List<dynamic>?;
      final items = (list ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ArticleModel.fromJson)
          .toList();
      return ApiResult.success(items);
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (e) {
      return ApiResult.failure(
        ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  Future<ApiResult<CategoryFeedResponse>> getMainCategories() async {
    return _getCategoryFeed(ApiEndpoints.mainCategories);
  }

  Future<ApiResult<CategoryFeedResponse>> getArticleCategories() async {
    return _getCategoryFeed(ApiEndpoints.rootCategories);
  }

  Future<ApiResult<CategoryFeedResponse>> getArticleSubCategories(
    int id,
  ) async {
    return _getCategoryFeed(ApiEndpoints.articleSubCategories(id));
  }

  Future<ApiResult<CategoryBannersResult>> getCategoryBanners(int id) async {
    try {
      final response = await client.dio.get(ApiEndpoints.categoryBanners(id));
      final data = response.data;
      if (data is! Map<String, dynamic>) {
        return ApiResult.failure(
          ApiError(message: 'Invalid response', type: ApiErrorType.unknown),
        );
      }
      return ApiResult.success(CategoryBannersResult.fromJson(data));
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (e) {
      return ApiResult.failure(
        ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  Future<ApiResult<CategoryFeedResponse>> _getCategoryFeed(String path) async {
    try {
      final response = await client.dio.get(path);
      final data = response.data;
      if (data is! Map<String, dynamic>) {
        return ApiResult.failure(
          ApiError(message: 'Invalid response', type: ApiErrorType.unknown),
        );
      }
      return ApiResult.success(CategoryFeedResponse.fromJson(data));
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (e) {
      return ApiResult.failure(
        ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  Future<ApiResult<ArticlesPageResult>> getArticles(int id) async {
    try {
      final response = await client.dio.get(ApiEndpoints.articles(id));
      final data = response.data;
      if (data is! Map<String, dynamic>) {
        return ApiResult.failure(
          ApiError(message: 'Invalid response', type: ApiErrorType.unknown),
        );
      }
      return ApiResult.success(ArticlesPageResult.fromJson(data));
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (e) {
      return ApiResult.failure(
        ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  Future<ApiResult<ArticleModel>> getArticleDetails(
    int id, {
    bool skipAccessPrompt = false,
  }) async {
    try {
      final response = await client.dio.get(
        ApiEndpoints.articleDetail(id),
        options: Options(extra: {skipAccessPromptExtraKey: skipAccessPrompt}),
      );

      final body = response.data;
      if (body is! Map) {
        return ApiResult.failure(
          ApiError(message: 'Invalid response', type: ApiErrorType.unknown),
        );
      }
      final message = body['message']?.toString();
      final denied = accessDenialFor(
        statusCode: response.statusCode,
        message: message,
      );
      final data = body['data'];
      if (denied != null || data is! Map) {
        return ApiResult.failure(
          denied ??
              ApiError(
                message: message ?? 'Invalid response',
                type: ApiErrorType.unknown,
                statusCode: response.statusCode,
              ),
        );
      }
      final json = data is Map<String, dynamic>
          ? data
          : Map<String, dynamic>.from(data);
      final model = ArticleModel.fromJson(json);
      if (model.id == null) {
        return ApiResult.failure(
          denied ??
              ApiError(
                message: message ?? 'Invalid response',
                type: ApiErrorType.unknown,
                statusCode: response.statusCode,
              ),
        );
      }

      return ApiResult.success(model);
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (e) {
      return ApiResult.failure(
        ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  /// Records a read for the article (POST articles/{id}/read).
  Future<ApiResult<void>> recordRead(int id) async {
    try {
      await client.dio.post(ApiEndpoints.articleRead(id));
      return ApiResult.success();
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (e) {
      return ApiResult.failure(
        ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  /// Toggles like for the article. Returns `({int likeCount, bool isLiked})`.
  Future<ApiResult<({int likeCount, bool isLiked})>> toggleLike(int id) async {
    try {
      final response = await client.dio.post(ApiEndpoints.articleLike(id));
      final json = response.data as Map<String, dynamic>;
      final data = json['data'] as Map<String, dynamic>;
      final likeCount = data['like_count'] as int? ?? 0;
      final isLiked = ArticleModel.parseIsLiked(
        json['liked'] ?? json['recorded'] ?? data['is_liked'],
      );
      return ApiResult.success((likeCount: likeCount, isLiked: isLiked));
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (e) {
      return ApiResult.failure(
        ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }
}
