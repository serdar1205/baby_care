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
  const ArticlesLoaded({
    required this.items,
    this.banners = const [],
    this.description = '',
  });

  final List<ArticleModel> items;
  final List<CategoryBannerModel> banners;
  final String description;

  @override
  List<Object?> get props => [items, banners, description];
}

final class ArticlesEmpty extends ArticlesState {
  const ArticlesEmpty();
}

final class ArticlesError extends ArticlesState {
  const ArticlesError(this.message, {this.errorType});

  final String message;
  final ApiErrorType? errorType;

  @override
  List<Object?> get props => [message, errorType];
}
