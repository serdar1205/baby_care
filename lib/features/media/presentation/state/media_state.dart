part of 'media_cubit.dart';

enum MediaStatus { idle, loading, success, failure }

@immutable
class MediaState extends Equatable {
  const MediaState({
    this.status = MediaStatus.idle,
    this.categories = const [],
    this.errorMessage,
  });

  final MediaStatus status;
  final List<MediaCategoryModel> categories;
  final String? errorMessage;

  MediaState copyWith({
    MediaStatus? status,
    List<MediaCategoryModel>? categories,
    String? errorMessage,
  }) {
    return MediaState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, categories, errorMessage];
}
