import 'article_details_dto.dart';
import 'category_feed.dart';

class ArticlesPageResult {
  const ArticlesPageResult({required this.articles, this.banners = const []});

  final List<ArticleModel> articles;
  final List<CategoryBannerModel> banners;

  factory ArticlesPageResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final articles = <ArticleModel>[];
    if (data is List) {
      for (final raw in data) {
        if (raw is Map) {
          articles.add(ArticleModel.fromJson(Map<String, dynamic>.from(raw)));
        }
      }
    }
    return ArticlesPageResult(
      articles: articles,
      banners: parseCategoryBanners(json['meta']),
    );
  }
}
