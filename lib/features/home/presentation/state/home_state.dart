part of 'home_cubit.dart';

enum NewArticlesStatus { initial, loading, success, failure }

enum MainCategoriesStatus { initial, loading, success, failure }

@immutable
class HomeState extends Equatable {
  const HomeState({
    this.newArticlesStatus = NewArticlesStatus.initial,
    this.newArticles = const [],
    this.newArticlesErrorType,
    this.mainCategoriesStatus = MainCategoriesStatus.initial,
    this.mainCategories = const [],
    this.mainCategoriesErrorType,
  });

  final NewArticlesStatus newArticlesStatus;
  final List<ArticleModel> newArticles;
  final ApiErrorType? newArticlesErrorType;
  final MainCategoriesStatus mainCategoriesStatus;
  final List<ArticleCategoryModel> mainCategories;
  final ApiErrorType? mainCategoriesErrorType;

  HomeState copyWith({
    NewArticlesStatus? newArticlesStatus,
    List<ArticleModel>? newArticles,
    ApiErrorType? newArticlesErrorType,
    MainCategoriesStatus? mainCategoriesStatus,
    List<ArticleCategoryModel>? mainCategories,
    ApiErrorType? mainCategoriesErrorType,
  }) {
    return HomeState(
      newArticlesStatus: newArticlesStatus ?? this.newArticlesStatus,
      newArticles: newArticles ?? this.newArticles,
      newArticlesErrorType: newArticlesErrorType,
      mainCategoriesStatus: mainCategoriesStatus ?? this.mainCategoriesStatus,
      mainCategories: mainCategories ?? this.mainCategories,
      mainCategoriesErrorType: mainCategoriesErrorType,
    );
  }

  @override
  List<Object?> get props => [
    newArticlesStatus,
    newArticles,
    newArticlesErrorType,
    mainCategoriesStatus,
    mainCategories,
    mainCategoriesErrorType,
  ];
}
