class ArticleModel {
  final int? id;
  final String? title;
  final String? description;
  final String? image;
  final String? video;
  final String? audioTm;
  final String? audioRu;
  final int? categoryId;
  final int? readCount;
  final int? viewCount;
  final int? likeCount;

  const ArticleModel({
    this.id,
    this.title,
    this.description,
    this.image,
    this.video,
    this.audioTm,
    this.audioRu,
    this.categoryId,
    this.readCount,
    this.viewCount,
    this.likeCount,
  });

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    return ArticleModel(
      id: json['id'] as int?,
      title: json['title'] as String?,
      description: json['description'] as String?,
      image: json['image'] as String?,
      video: json['video'] as String?,
      audioTm: json['audio_tm'] as String?,
      audioRu: json['audio_ru'] as String?,
      categoryId: json['category_id'] as int?,
      readCount: json['read_count'] as int?,
      viewCount: json['view_count'] as int?,
      likeCount: json['like_count'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image': image,
      'video': video,
      'audio_tm': audioTm,
      'audio_ru': audioRu,
      'category_id': categoryId,
      'read_count': readCount,
      'view_count': viewCount,
      'like_count': likeCount,
    };
  }

  ArticleModel copyWith({
    int? id,
    String? title,
    String? description,
    String? image,
    String? video,
    String? audioTm,
    String? audioRu,
    int? categoryId,
    int? readCount,
    int? viewCount,
    int? likeCount,
  }) {
    return ArticleModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      image: image ?? this.image,
      video: video ?? this.video,
      audioTm: audioTm ?? this.audioTm,
      audioRu: audioRu ?? this.audioRu,
      categoryId: categoryId ?? this.categoryId,
      readCount: readCount ?? this.readCount,
      viewCount: viewCount ?? this.viewCount,
      likeCount: likeCount ?? this.likeCount,
    );
  }

  /// helpers
  bool get hasVideo => video != null && video!.isNotEmpty;
  bool get hasAudioTm => audioTm != null && audioTm!.isNotEmpty;
  bool get hasAudioRu => audioRu != null && audioRu!.isNotEmpty;
}