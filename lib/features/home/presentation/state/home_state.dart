part of 'home_cubit.dart';

enum NewArticlesStatus { initial, loading, success, failure }

enum MainCategoriesStatus { initial, loading, success, failure }

@immutable
class HomeState extends Equatable {
  const HomeState({
    this.newArticlesStatus = NewArticlesStatus.initial,
    this.newArticles = const [],
    this.newArticlesError,
    this.mainCategoriesStatus = MainCategoriesStatus.initial,
    this.mainCategories = const [],
    this.mainCategoriesError,
  });

  final NewArticlesStatus newArticlesStatus;
  final List<ArticleModel> newArticles;
  final String? newArticlesError;
  final MainCategoriesStatus mainCategoriesStatus;
  final List<ArticleCategoryModel> mainCategories;
  final String? mainCategoriesError;

  HomeState copyWith({
    NewArticlesStatus? newArticlesStatus,
    List<ArticleModel>? newArticles,
    String? newArticlesError,
    MainCategoriesStatus? mainCategoriesStatus,
    List<ArticleCategoryModel>? mainCategories,
    String? mainCategoriesError,
  }) {
    return HomeState(
      newArticlesStatus: newArticlesStatus ?? this.newArticlesStatus,
      newArticles: newArticles ?? this.newArticles,
      newArticlesError: newArticlesError,
      mainCategoriesStatus: mainCategoriesStatus ?? this.mainCategoriesStatus,
      mainCategories: mainCategories ?? this.mainCategories,
      mainCategoriesError: mainCategoriesError,
    );
  }

  @override
  List<Object?> get props => [
    newArticlesStatus,
    newArticles,
    newArticlesError,
    mainCategoriesStatus,
    mainCategories,
    mainCategoriesError,
  ];
}
