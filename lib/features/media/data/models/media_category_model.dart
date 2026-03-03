class MediaCategoryModel {
  final int id;
  final String title;
  final String cover;
  final String type;

  const MediaCategoryModel({
    required this.id,
    required this.title,
    required this.cover,
    required this.type,
  });

  factory MediaCategoryModel.fromJson(Map<String, dynamic> json) {
    return MediaCategoryModel(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      cover: json['cover'] as String? ?? '',
      type: json['type'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'title': title, 'cover': cover, 'type': type};
  }
}
