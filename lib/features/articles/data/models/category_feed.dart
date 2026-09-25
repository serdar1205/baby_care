import 'category_dto.dart';

int? parseJsonInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

class AdBannerModel {
  const AdBannerModel({
    required this.id,
    required this.image,
    required this.linkType,
    this.link,
    this.articleId,
    this.deeplink,
    this.sortOrder = 0,
  });

  final int id;
  final String image;
  final String linkType;
  final String? link;
  final int? articleId;
  final String? deeplink;
  final int sortOrder;

  factory AdBannerModel.fromJson(Map<String, dynamic> json) {
    return AdBannerModel(
      id: parseJsonInt(json['id']) ?? 0,
      image: json['image']?.toString() ?? '',
      linkType: json['link_type']?.toString() ?? '',
      link: json['link']?.toString(),
      articleId: parseJsonInt(json['article_id']),
      deeplink: json['deeplink']?.toString(),
      sortOrder: parseJsonInt(json['sort_order']) ?? 0,
    );
  }
}

class CategoryBannerModel {
  const CategoryBannerModel({
    required this.id,
    required this.image,
    this.sortOrder = 0,
    this.link,
  });

  final int id;
  final String image;
  final int sortOrder;
  final String? link;

  factory CategoryBannerModel.fromJson(Map<String, dynamic> json) {
    return CategoryBannerModel(
      id: parseJsonInt(json['id']) ?? 0,
      image: json['image']?.toString() ?? '',
      sortOrder: parseJsonInt(json['sort_order']) ?? 0,
      link: json['link']?.toString(),
    );
  }
}

/// An ad banner is inserted after each full group of this many categories.
const int adBannerCategoryInterval = 4;

List<AdBannerModel> uniqueAdBanners(Iterable<CategoryFeedItem> items) {
  final seen = <int>{};
  final banners = <AdBannerModel>[];
  for (final item in items) {
    if (item is! CategoryFeedBanner) continue;
    if (seen.add(item.banner.id)) {
      banners.add(item.banner);
    }
  }
  return banners;
}

sealed class CategoryFeedItem {
  const CategoryFeedItem();
}

class CategoryFeedCategory extends CategoryFeedItem {
  const CategoryFeedCategory(this.category);

  final ArticleCategoryModel category;
}

class CategoryFeedBanner extends CategoryFeedItem {
  const CategoryFeedBanner(this.banner);

  final AdBannerModel banner;
}

class CategoryFeedResponse {
  const CategoryFeedResponse({required this.items, this.banners = const []});

  final List<CategoryFeedItem> items;
  final List<CategoryBannerModel> banners;

  List<ArticleCategoryModel> get categories => items
      .whereType<CategoryFeedCategory>()
      .map((item) => item.category)
      .toList();

  factory CategoryFeedResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final items = <CategoryFeedItem>[];
    if (data is List) {
      for (final raw in data) {
        if (raw is! Map) continue;
        final map = Map<String, dynamic>.from(raw);
        final type = map['item_type']?.toString() ?? 'category';
        if (type == 'banner') {
          items.add(CategoryFeedBanner(AdBannerModel.fromJson(map)));
        } else if (type == 'category') {
          items.add(CategoryFeedCategory(ArticleCategoryModel.fromJson(map)));
        }
      }
    }
    return CategoryFeedResponse(
      items: items,
      banners: parseCategoryBanners(json['meta']),
    );
  }
}

List<CategoryBannerModel> parseCategoryBanners(dynamic meta) {
  if (meta is! Map) return const [];
  final raw = meta['banners'];
  if (raw is! List) return const [];
  final banners = <CategoryBannerModel>[];
  for (final item in raw) {
    if (item is Map) {
      banners.add(
        CategoryBannerModel.fromJson(Map<String, dynamic>.from(item)),
      );
    }
  }
  banners.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  return banners;
}
