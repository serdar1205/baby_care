part of 'articles_cubit.dart';


sealed class ArticlesState extends Equatable {
  const ArticlesState();

  @override
  List<Object?> get props => [];
}

final class ArticlesInitial extends ArticlesState {
  const ArticlesInitial();
}

final class ArticlesLoading extends ArticlesState {
  const ArticlesLoading();
}

final class ArticlesLoaded extends ArticlesState {
  final List<ArticleCategoryModel> items; // замени на свою модель статьи
  const ArticlesLoaded(this.items);

  @override
  List<Object?> get props => [items];
}

final class ArticlesEmpty extends ArticlesState {
  const ArticlesEmpty();
}

final class ArticlesError extends ArticlesState {
  final String message;
  const ArticlesError(this.message);

  @override
  List<Object?> get props => [message];
}
