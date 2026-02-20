
import 'package:baby_care/core/result/api_result.dart';

import 'articles_api.dart';
import 'models/category_dto.dart';

class ArticlesRepository {
  final ArticlesApi remote;

  ArticlesRepository(this.remote);

  Future<ApiResult<List<ArticleCategoryModel>>>  getArticleCategories() {
    return remote.getArticleCategories();
  }
  Future<ApiResult<List<ArticleCategoryModel>>>  getArticleSubCategories(int id) {
    return remote.getArticleSubCategories(id);
  }
  Future<ApiResult<List<ArticleCategoryModel>>>  getArticles(int id) {
    return remote.getArticles(id);
  }
}
