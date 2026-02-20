import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/constants/strings/endpoints.dart';
import 'package:baby_care/core/network/dio_client.dart';
import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/core/result/dio_error_mapper.dart';
import 'package:baby_care/core/storage/secure_storage.dart';
import 'package:dio/dio.dart';

import 'models/article_details_dto.dart';
import 'models/category_dto.dart';

class ArticlesApi {
  final DioClient client;

  ArticlesApi(this.client);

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
  Future<ApiResult<List<ArticleCategoryModel>>> getArticleSubCategories(int id) async {
    try {
      final response = await client.dio.get(ApiEndpoints.articleSubCategories(id));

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
}
