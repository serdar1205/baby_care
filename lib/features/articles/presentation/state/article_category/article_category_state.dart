part of 'article_category_cubit.dart';

sealed class ArticleCategoriesState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class ArticleCategoriesInitial extends ArticleCategoriesState {}

final class ArticleCategoriesLoading extends ArticleCategoriesState {}

final class ArticleCategoriesLoaded extends ArticleCategoriesState {
  final List<ArticleCategoryModel> categories;

  ArticleCategoriesLoaded(this.categories);

  @override
  List<Object?> get props => [categories];
}

final class ArticleCategoriesError extends ArticleCategoriesState {
  final ApiErrorType? errorType;

  ArticleCategoriesError(this.errorType);

  @override
  List<Object?> get props => [errorType];
}
