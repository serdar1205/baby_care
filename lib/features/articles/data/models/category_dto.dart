class CategoriesResponse {
  final bool success;
  final List<ArticleCategoryModel> data;

  CategoriesResponse({
    required this.success,
    required this.data,
  });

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
  final String image;
  final int order;
  final int? categoryId;
  final bool hasSubCat;

  ArticleCategoryModel({
    required this.id,
    required this.title,
    // required this.titleTm,
    // required this.titleRu,
    required this.image,
    required this.order,
    this.categoryId,
    this.hasSubCat = false,
  });

  factory ArticleCategoryModel.fromJson(Map<String, dynamic> json) {
    return ArticleCategoryModel(
      id: json['id'],
      title: json['title'] ?? '',
      // titleTm: json['title_tm'] ?? '',
      // titleRu: json['title_ru'] ?? '',
      image: json['image'] ?? '',
      order: json['order'] ?? 0,
      categoryId: json['category_id'],
      hasSubCat: (json['subcategory']) != null ? true : false,
    );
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
