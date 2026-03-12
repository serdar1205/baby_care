import 'package:baby_care/core/constants/strings/endpoints.dart';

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
  final bool isLiked;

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
    this.isLiked = false,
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
      isLiked: json['is_liked'] as bool? ?? false,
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
      'is_liked': isLiked,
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
    bool? isLiked,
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
      isLiked: isLiked ?? this.isLiked,
    );
  }

  bool get hasVideo => video != null && video!.isNotEmpty;
  bool get hasAudioTm => audioTm != null && audioTm!.isNotEmpty;
  bool get hasAudioRu => audioRu != null && audioRu!.isNotEmpty;

  /// Returns an absolute video URL. If [video] is a relative path,
  /// the server origin from [ApiEndpoints.baseUrl] is prepended.
  String get fullVideoUrl {
    if (video == null || video!.isEmpty) return '';
    final uri = Uri.tryParse(video!);
    if (uri != null && uri.hasScheme) return video!;
    final baseUri = Uri.parse(ApiEndpoints.baseUrl);
    final origin = '${baseUri.scheme}://${baseUri.host}:${baseUri.port}';
    return '$origin$video';
  }

  /// Returns an absolute audio URL for TM. If [audioTm] is a relative path,
  /// the server origin from [ApiEndpoints.baseUrl] is prepended.
  String get fullAudioTmUrl => _fullAudioUrl(audioTm);

  /// Returns an absolute audio URL for RU. If [audioRu] is a relative path,
  /// the server origin from [ApiEndpoints.baseUrl] is prepended.
  String get fullAudioRuUrl => _fullAudioUrl(audioRu);

  /// Returns the audio URL for the given locale: Ru for [locale].languageCode == 'ru', else Tm.
  /// Empty string if no audio is available for that locale.
  String fullAudioUrlForLocale(dynamic locale) {
    final code = locale?.languageCode?.toString() ?? '';
    if (code == 'ru') return fullAudioRuUrl;
    return fullAudioTmUrl;
  }

  static String _fullAudioUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    final uri = Uri.tryParse(path);
    if (uri != null && uri.hasScheme) return path;
    final baseUri = Uri.parse(ApiEndpoints.baseUrl);
    final origin = '${baseUri.scheme}://${baseUri.host}:${baseUri.port}';
    return '$origin$path';
  }
}
