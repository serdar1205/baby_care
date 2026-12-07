part of 'home_cubit.dart';

enum NewArticlesStatus { initial, loading, success, failure }

enum MainCategoriesStatus { initial, loading, success, failure }

enum NewVideosStatus { initial, loading, success, failure }

@immutable
class HomeState extends Equatable {
  const HomeState({
    this.newArticlesStatus = NewArticlesStatus.initial,
    this.newArticles = const [],
    this.newArticlesErrorType,
    this.mainCategoriesStatus = MainCategoriesStatus.initial,
    this.mainFeed = const [],
    this.mainCategoriesErrorType,
    this.newVideosStatus = NewVideosStatus.initial,
    this.newVideos = const [],
    this.newVideosErrorType,
  });

  final NewArticlesStatus newArticlesStatus;
  final List<ArticleModel> newArticles;
  final ApiErrorType? newArticlesErrorType;
  final MainCategoriesStatus mainCategoriesStatus;
  final List<CategoryFeedItem> mainFeed;
  final ApiErrorType? mainCategoriesErrorType;

  List<ArticleCategoryModel> get mainCategories => mainFeed
      .whereType<CategoryFeedCategory>()
      .map((item) => item.category)
      .toList();
  final NewVideosStatus newVideosStatus;
  final List<MediaFileModel> newVideos;
  final ApiErrorType? newVideosErrorType;

  HomeState copyWith({
    NewArticlesStatus? newArticlesStatus,
    List<ArticleModel>? newArticles,
    ApiErrorType? newArticlesErrorType,
    MainCategoriesStatus? mainCategoriesStatus,
    List<CategoryFeedItem>? mainFeed,
    ApiErrorType? mainCategoriesErrorType,
    NewVideosStatus? newVideosStatus,
    List<MediaFileModel>? newVideos,
    ApiErrorType? newVideosErrorType,
  }) {
    return HomeState(
      newArticlesStatus: newArticlesStatus ?? this.newArticlesStatus,
      newArticles: newArticles ?? this.newArticles,
      newArticlesErrorType: newArticlesErrorType,
      mainCategoriesStatus: mainCategoriesStatus ?? this.mainCategoriesStatus,
      mainFeed: mainFeed ?? this.mainFeed,
      mainCategoriesErrorType: mainCategoriesErrorType,
      newVideosStatus: newVideosStatus ?? this.newVideosStatus,
      newVideos: newVideos ?? this.newVideos,
      newVideosErrorType: newVideosErrorType,
    );
  }

  @override
  List<Object?> get props => [
    newArticlesStatus,
    newArticles,
    newArticlesErrorType,
    mainCategoriesStatus,
    mainFeed,
    mainCategoriesErrorType,
    newVideosStatus,
    newVideos,
    newVideosErrorType,
  ];
}
