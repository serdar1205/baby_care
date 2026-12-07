part of 'article_sub_category_cubit.dart';

sealed class ArticleSubCategoryState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class ArticleSubCategoriesLoading extends ArticleSubCategoryState {}

final class ArticleSubCategoriesLoaded extends ArticleSubCategoryState {
  ArticleSubCategoriesLoaded(this.feed);

  final CategoryFeedResponse feed;

  List<CategoryFeedItem> get items => feed.items;

  List<CategoryBannerModel> get banners => feed.banners;

  String get description => feed.description;

  @override
  List<Object?> get props => [feed.items, feed.banners, feed.description];
}

final class ArticleSubCategoriesError extends ArticleSubCategoryState {
  ArticleSubCategoriesError(this.errorType);

  final ApiErrorType? errorType;

  @override
  List<Object?> get props => [errorType];
}
