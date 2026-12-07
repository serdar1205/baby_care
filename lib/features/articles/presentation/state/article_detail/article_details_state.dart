part of 'article_details_cubit.dart';

sealed class ArticleDetailsState extends Equatable {
  const ArticleDetailsState();

  @override
  List<Object?> get props => [];
}

final class ArticleDetailsInitial extends ArticleDetailsState {
  const ArticleDetailsInitial();
}

final class ArticleDetailsLoading extends ArticleDetailsState {
  const ArticleDetailsLoading();
}

final class ArticleDetailsLoaded extends ArticleDetailsState {
  final ArticleModel article;
  final bool isLikeUpdating;

  const ArticleDetailsLoaded(this.article, {this.isLikeUpdating = false});

  @override
  List<Object?> get props => [article, isLikeUpdating];
}

final class ArticleDetailsError extends ArticleDetailsState {
  final String message;
  const ArticleDetailsError(this.message);

  @override
  List<Object?> get props => [message];
}

final class ArticleDetailsUnauthorized extends ArticleDetailsState {
  const ArticleDetailsUnauthorized();
}
