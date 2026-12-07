import 'package:baby_care/core/localization/localized_content.dart';

import 'article_details_dto.dart';

class CategoriesResponse {
  final bool success;
  final List<ArticleCategoryModel> data;

  CategoriesResponse({required this.success, required this.data});

  factory CategoriesResponse.fromJson(Map<String, dynamic> json) {
    return CategoriesResponse(
      success: json['success'] ?? false,
      data: (json['data'] as List<dynamic>)
          .map((e) => ArticleCategoryModel.fromJson(e))
          .toList(),
    );
  }
}

class ArticleCategoryModel {
  final int id;
  final String title;
  // final String titleTm;
  // final String titleRu;
  final List<ArticleImageItem> images;

  final String image;
  final int order;
  final int? categoryId;
  final bool hasSubCat;

  ArticleCategoryModel({
    required this.id,
    required this.title,
    // required this.titleTm,
    // required this.titleRu,
    this.images = const [],

    required this.image,
    required this.order,
    this.categoryId,
    this.hasSubCat = false,
  });

  factory ArticleCategoryModel.fromJson(Map<String, dynamic> json) {
    final imagesRaw = json['images'];
    final List<ArticleImageItem> imagesList = [];
    if (imagesRaw is List) {
      for (final e in imagesRaw) {
        if (e is Map<String, dynamic>) {
          imagesList.add(ArticleImageItem.fromJson(e));
        }
      }
    }
    return ArticleCategoryModel(
      id: json['id'],
      title: localizedJsonField(json, baseKey: 'title'),
      // titleTm: json['title_tm'] ?? '',
      // titleRu: json['title_ru'] ?? '',
      images: imagesList,
      image: json['image'] ?? '',
      order: json['order'] ?? 0,
      categoryId: json['category_id'],
      hasSubCat: (json['subcategory']) != null ? true : false,
    );
  }

  String get coverImage {
    if (images.isNotEmpty) {
      final url = images.first.image;
      if (url != null && url.isNotEmpty) return url;
    }
    return image;
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "title": title,
      // "title_tm": titleTm,
      // "title_ru": titleRu,
      "image": image,
      "order": order,
      "category_id": categoryId,
    };
  }
}
