import 'package:baby_care/core/result/api_result.dart';

import 'articles_api.dart';
import 'models/article_details_dto.dart';
import 'models/articles_page_result.dart';
import 'models/category_feed.dart';

class ArticlesRepository {
  final ArticlesApi remote;

  ArticlesRepository(this.remote);

  Future<ApiResult<List<ArticleModel>>> getNewArticles() {
    return remote.getNewArticles();
  }

  Future<ApiResult<List<ArticleModel>>> searchArticles(String query) {
    return remote.searchArticles(query);
  }

  Future<ApiResult<CategoryFeedResponse>> getMainCategories() {
    return remote.getMainCategories();
  }

  Future<ApiResult<CategoryFeedResponse>> getArticleCategories() {
    return remote.getArticleCategories();
  }

  Future<ApiResult<CategoryFeedResponse>> getArticleSubCategories(int id) {
    return remote.getArticleSubCategories(id);
  }

  Future<ApiResult<CategoryBannersResult>> getCategoryBanners(int id) {
    return remote.getCategoryBanners(id);
  }

  Future<ApiResult<ArticlesPageResult>> getArticles(int id) {
    return remote.getArticles(id);
  }

  Future<ApiResult<ArticleModel>> getArticleDetails(
    int id, {
    bool skipAccessPrompt = false,
  }) {
    return remote.getArticleDetails(id, skipAccessPrompt: skipAccessPrompt);
  }

  Future<ApiResult<void>> recordRead(int id) {
    return remote.recordRead(id);
  }

  Future<ApiResult<({int likeCount, bool isLiked})>> toggleLike(int id) {
    return remote.toggleLike(id);
  }
}
