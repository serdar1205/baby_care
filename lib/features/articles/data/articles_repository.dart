import 'package:baby_care/core/result/api_result.dart';

import 'articles_api.dart';
import 'models/article_details_dto.dart';
import 'models/category_dto.dart';

class ArticlesRepository {
  final ArticlesApi remote;

  ArticlesRepository(this.remote);

  Future<ApiResult<List<ArticleModel>>> getNewArticles() {
    return remote.getNewArticles();
  }

  Future<ApiResult<List<ArticleModel>>> searchArticles(String query) {
    return remote.searchArticles(query);
  }

  Future<ApiResult<List<ArticleCategoryModel>>> getMainCategories() {
    return remote.getMainCategories();
  }

  Future<ApiResult<List<ArticleCategoryModel>>> getArticleCategories() {
    return remote.getArticleCategories();
  }

  Future<ApiResult<List<ArticleCategoryModel>>> getArticleSubCategories(
    int id,
  ) {
    return remote.getArticleSubCategories(id);
  }

  Future<ApiResult<List<ArticleCategoryModel>>> getArticles(int id) {
    return remote.getArticles(id);
  }

  Future<ApiResult<ArticleModel>> getArticleDetails(int id) {
    return remote.getArticleDetails(id);
  }

  Future<ApiResult<void>> recordRead(int id) {
    return remote.recordRead(id);
  }

  Future<ApiResult<({int likeCount, bool recorded})>> toggleLike(int id) {
    return remote.toggleLike(id);
  }
}
