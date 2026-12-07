part of 'search_cubit.dart';

enum SearchStatus { idle, loading, success, failure, empty }

final class SearchState extends Equatable {
  const SearchState({
    this.status = SearchStatus.idle,
    this.items = const [],
    this.errorMessage,
  });

  final SearchStatus status;
  final List<ArticleModel> items;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, items, errorMessage];
}
