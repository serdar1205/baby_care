import 'package:baby_care/features/articles/data/articles_repository.dart';
import 'package:baby_care/features/articles/data/models/article_details_dto.dart';
import 'package:baby_care/features/articles/data/models/category_dto.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._articlesRepository) : super(const HomeState());

  final ArticlesRepository _articlesRepository;

  Future<void> loadMainCategories() async {
    emit(
      state.copyWith(
        mainCategoriesStatus: MainCategoriesStatus.loading,
        mainCategoriesError: null,
      ),
    );

    final result = await _articlesRepository.getMainCategories();

    if (result.isSuccess) {
      emit(
        state.copyWith(
          mainCategoriesStatus: MainCategoriesStatus.success,
          mainCategories: result.data ?? [],
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        mainCategoriesStatus: MainCategoriesStatus.failure,
        mainCategories: const [],
        mainCategoriesError:
            result.error?.message ?? 'Failed to load categories',
      ),
    );
  }

  Future<void> loadNewArticles() async {
    emit(
      state.copyWith(
        newArticlesStatus: NewArticlesStatus.loading,
        newArticlesError: null,
      ),
    );

    final result = await _articlesRepository.getNewArticles();

    if (result.isSuccess) {
      emit(
        state.copyWith(
          newArticlesStatus: NewArticlesStatus.success,
          newArticles: result.data ?? [],
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        newArticlesStatus: NewArticlesStatus.failure,
        newArticles: const [],
        newArticlesError:
            result.error?.message ?? 'Failed to load new articles',
      ),
    );
  }
}
