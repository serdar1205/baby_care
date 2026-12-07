import 'package:baby_care/features/articles/data/articles_repository.dart';
import 'package:baby_care/features/articles/data/models/article_details_dto.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._repository) : super(const SearchState());

  final ArticlesRepository _repository;

  Future<void> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) {
      emit(const SearchState(status: SearchStatus.idle, items: []));
      return;
    }

    emit(SearchState(status: SearchStatus.loading, items: []));

    final result = await _repository.searchArticles(q);

    if (result.isSuccess) {
      final items = result.data ?? [];
      if (items.isEmpty) {
        emit(SearchState(status: SearchStatus.empty, items: []));
      } else {
        emit(SearchState(status: SearchStatus.success, items: items));
      }
    } else {
      emit(
        SearchState(
          status: SearchStatus.failure,
          items: [],
          errorMessage: result.error?.message ?? 'Error',
        ),
      );
    }
  }
}
