import 'package:baby_care/core/constants/strings/endpoints.dart';
import 'package:baby_care/core/network/dio_client.dart';
import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/core/result/dio_error_mapper.dart';
import 'package:dio/dio.dart';

import 'models/article_details_dto.dart';
import 'models/category_dto.dart';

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

  Future<ApiResult<List<ArticleCategoryModel>>> getMainCategories() async {
    try {
      final response = await client.dio.get(ApiEndpoints.mainCategories);
      final model = CategoriesResponse.fromJson(response.data);
      return ApiResult.success(model.data);
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (e) {
      return ApiResult.failure(
        ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  Future<ApiResult<List<ArticleCategoryModel>>> getArticleCategories() async {
    try {
      final response = await client.dio.get(ApiEndpoints.rootCategories);

      final model = CategoriesResponse.fromJson(response.data);
      return ApiResult.success(model.data);
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (e) {
      return ApiResult.failure(
        ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  Future<ApiResult<List<ArticleCategoryModel>>> getArticleSubCategories(
    int id,
  ) async {
    try {
      final response = await client.dio.get(
        ApiEndpoints.articleSubCategories(id),
      );

      final model = CategoriesResponse.fromJson(response.data);

      return ApiResult.success(model.data);
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (e) {
      return ApiResult.failure(
        ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  Future<ApiResult<List<ArticleCategoryModel>>> getArticles(int id) async {
    try {
      final response = await client.dio.get(ApiEndpoints.articles(id));

      final model = CategoriesResponse.fromJson(response.data);

      return ApiResult.success(model.data);
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (e) {
      return ApiResult.failure(
        ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  Future<ApiResult<ArticleModel>> getArticleDetails(int id) async {
    try {
      final response = await client.dio.get(ApiEndpoints.articleDetail(id));

      final model = ArticleModel.fromJson(response.data['data']);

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
      final isLiked =
          (json['liked'] as bool?) ??
          (json['recorded'] as bool?) ??
          (data['is_liked'] as bool?) ??
          false;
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
