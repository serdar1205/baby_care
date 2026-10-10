part of 'media_files_cubit.dart';

enum MediaFilesStatus { idle, loading, success, failure }

@immutable
class MediaFilesState extends Equatable {
  const MediaFilesState({
    this.status = MediaFilesStatus.idle,
    this.items = const [],
    this.banners = const [],
    this.meta,
    this.errorMessage,
    this.isLoadingMore = false,
  });

  final MediaFilesStatus status;
  final List<MediaFileModel> items;
  final List<CategoryBannerModel> banners;
  final MediaFilesMeta? meta;
  final String? errorMessage;
  final bool isLoadingMore;

  MediaFilesState copyWith({
    MediaFilesStatus? status,
    List<MediaFileModel>? items,
    List<CategoryBannerModel>? banners,
    MediaFilesMeta? meta,
    String? errorMessage,
    bool? isLoadingMore,
  }) {
    return MediaFilesState(
      status: status ?? this.status,
      items: items ?? this.items,
      banners: banners ?? this.banners,
      meta: meta ?? this.meta,
      errorMessage: errorMessage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  bool get hasMore => meta?.hasMore ?? false;

  @override
  List<Object?> get props => [
    status,
    items,
    banners,
    meta,
    errorMessage,
    isLoadingMore,
  ];
}
