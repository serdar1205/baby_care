import 'package:baby_care/features/articles/data/articles_repository.dart';
import 'package:baby_care/features/articles/data/models/category_dto.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'articles_state.dart';


class ArticlesCubit extends Cubit<ArticlesState> {
  final ArticlesRepository repository;

  ArticlesCubit(this.repository) : super(const ArticlesInitial());

  Future<void> load(int categoryId) async {
    emit(const ArticlesLoading());

    final result = await repository.getArticles(categoryId);

    if (result.isSuccess) {
      final items = result.data ?? [];
      if (items.isEmpty) {
        emit(const ArticlesEmpty());
      } else {
        emit(ArticlesLoaded(items));
      }
    } else {
      emit(ArticlesError(result.error?.message ?? 'Error'));
    }
  }
}

