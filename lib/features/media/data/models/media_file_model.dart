import 'package:baby_care/features/articles/data/models/category_feed.dart';

class MediaFileCategoryInfo {
  final int id;
  final String title;
  final String type;

  const MediaFileCategoryInfo({
    required this.id,
    required this.title,
    required this.type,
  });

  factory MediaFileCategoryInfo.fromJson(Map<String, dynamic> json) {
    return MediaFileCategoryInfo(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      type: json['type'] as String? ?? '',
    );
  }
}

class MediaFileModel {
  final int id;
  final String title;
  final String? image;
  final String streamUrl;
  final String? hlsUrl;
  final int categoryMediaId;
  final MediaFileCategoryInfo? category;
  final int viewCount;
  final int likeCount;
  final bool isLiked;

  const MediaFileModel({
    required this.id,
    required this.title,
    required this.image,
    required this.streamUrl,
    this.hlsUrl,
    required this.categoryMediaId,
    this.category,
    this.viewCount = 0,
    this.likeCount = 0,
    this.isLiked = false,
  });

  /// HLS ladder when the server has one; otherwise the progressive mp4.
  String get playbackUrl {
    final hls = hlsUrl;
    if (hls != null && hls.isNotEmpty) return hls;
    return streamUrl;
  }

  factory MediaFileModel.fromJson(Map<String, dynamic> json) {
    return MediaFileModel(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      image: json['image'],
      streamUrl: json['stream_url'] as String? ?? '',
      hlsUrl: _optionalUrl(json['hls_url']),
      categoryMediaId: json['category_media_id'] as int,
      category: json['category'] != null
          ? MediaFileCategoryInfo.fromJson(
              json['category'] as Map<String, dynamic>,
            )
          : null,
      viewCount: json['view_count'] as int? ?? 0,
      likeCount: json['like_count'] as int? ?? 0,
      isLiked: json['is_liked'] as bool? ?? false,
    );
  }

  MediaFileModel copyWith({int? likeCount, bool? isLiked}) {
    return MediaFileModel(
      id: id,
      title: title,
      image: image,
      streamUrl: streamUrl,
      hlsUrl: hlsUrl,
      categoryMediaId: categoryMediaId,
      category: category,
      viewCount: viewCount,
      likeCount: likeCount ?? this.likeCount,
      isLiked: isLiked ?? this.isLiked,
    );
  }

  static String? _optionalUrl(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

/// Response from POST media-files/{id}/like
class MediaLikeResponse {
  const MediaLikeResponse({required this.likeCount, required this.isLiked});

  final int likeCount;
  final bool isLiked;

  factory MediaLikeResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    final likeCount = data['like_count'] as int? ?? 0;
    final isLiked =
        (json['liked'] as bool?) ?? (data['is_liked'] as bool?) ?? false;
    return MediaLikeResponse(likeCount: likeCount, isLiked: isLiked);
  }
}

class MediaFilesMeta {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final List<CategoryBannerModel> banners;

  const MediaFilesMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.banners = const [],
  });

  factory MediaFilesMeta.fromJson(Map<String, dynamic> json) {
    return MediaFilesMeta(
      currentPage: json['current_page'] as int? ?? 1,
      lastPage: json['last_page'] as int? ?? 1,
      perPage: json['per_page'] as int? ?? 15,
      total: json['total'] as int? ?? 0,
      banners: parseCategoryBanners(json),
    );
  }

  MediaFilesMeta copyWith({
    int? currentPage,
    int? lastPage,
    int? perPage,
    int? total,
    List<CategoryBannerModel>? banners,
  }) {
    return MediaFilesMeta(
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      perPage: perPage ?? this.perPage,
      total: total ?? this.total,
      banners: banners ?? this.banners,
    );
  }

  bool get hasMore => currentPage < lastPage;
}

class MediaFilesResponse {
  final List<MediaFileModel> data;
  final MediaFilesMeta meta;

  const MediaFilesResponse({required this.data, required this.meta});

  List<CategoryBannerModel> get banners => meta.banners;
}
