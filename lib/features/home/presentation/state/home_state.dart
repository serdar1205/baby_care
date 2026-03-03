part of 'home_cubit.dart';

enum NewArticlesStatus { initial, loading, success, failure }

@immutable
class HomeState extends Equatable {
  const HomeState({
    this.newArticlesStatus = NewArticlesStatus.initial,
    this.newArticles = const [],
    this.newArticlesError,
  });

  final NewArticlesStatus newArticlesStatus;
  final List<ArticleModel> newArticles;
  final String? newArticlesError;

  HomeState copyWith({
    NewArticlesStatus? newArticlesStatus,
    List<ArticleModel>? newArticles,
    String? newArticlesError,
  }) {
    return HomeState(
      newArticlesStatus: newArticlesStatus ?? this.newArticlesStatus,
      newArticles: newArticles ?? this.newArticles,
      newArticlesError: newArticlesError,
    );
  }

  @override
  List<Object?> get props => [newArticlesStatus, newArticles, newArticlesError];
}
