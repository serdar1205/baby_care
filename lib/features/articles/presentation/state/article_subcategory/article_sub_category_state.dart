part of 'article_sub_category_cubit.dart';

sealed class ArticleSubCategoryState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class ArticleSubCategoriesLoading extends ArticleSubCategoryState {}

final class ArticleSubCategoriesLoaded extends ArticleSubCategoryState {
  final List<ArticleCategoryModel> categories;

  ArticleSubCategoriesLoaded(this.categories);

  @override
  List<Object?> get props => [categories];
}

final class ArticleSubCategoriesError extends ArticleSubCategoryState {
  final ApiErrorType? errorType;

  ArticleSubCategoriesError(this.errorType);

  @override
  List<Object?> get props => [errorType];
}
