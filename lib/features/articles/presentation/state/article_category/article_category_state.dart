part of 'article_category_cubit.dart';

sealed class ArticleCategoriesState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class ArticleCategoriesInitial extends ArticleCategoriesState {}

final class ArticleCategoriesLoading extends ArticleCategoriesState {}

final class ArticleCategoriesLoaded extends ArticleCategoriesState {
  ArticleCategoriesLoaded(this.feed);

  final CategoryFeedResponse feed;

  List<CategoryFeedItem> get items => feed.items;

  List<ArticleCategoryModel> get categories => feed.categories;

  @override
  List<Object?> get props => [feed.items, feed.banners];
}

final class ArticleCategoriesError extends ArticleCategoriesState {
  ArticleCategoriesError(this.errorType);

  final ApiErrorType? errorType;

  @override
  List<Object?> get props => [errorType];
}
