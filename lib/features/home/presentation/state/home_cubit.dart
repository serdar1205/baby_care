import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/features/articles/data/articles_repository.dart';
import 'package:baby_care/features/articles/data/models/article_details_dto.dart';
import 'package:baby_care/features/articles/data/models/category_dto.dart';
import 'package:baby_care/features/articles/data/models/category_feed.dart';
import 'package:baby_care/features/media/data/media_repository.dart';
import 'package:baby_care/features/media/data/models/media_file_model.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._articlesRepository, this._mediaRepository)
    : super(const HomeState());

  final ArticlesRepository _articlesRepository;
  final MediaRepository _mediaRepository;

  Future<void> loadMainCategories() async {
    emit(
      state.copyWith(
        mainCategoriesStatus: MainCategoriesStatus.loading,
        mainCategoriesErrorType: null,
      ),
    );

    final result = await _articlesRepository.getMainCategories();

    if (result.isSuccess) {
      emit(
        state.copyWith(
          mainCategoriesStatus: MainCategoriesStatus.success,
          mainFeed: result.data?.items ?? const [],
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        mainCategoriesStatus: MainCategoriesStatus.failure,
        mainFeed: const [],
        mainCategoriesErrorType: result.error?.type,
      ),
    );
  }

  Future<void> loadNewArticles() async {
    emit(
      state.copyWith(
        newArticlesStatus: NewArticlesStatus.loading,
        newArticlesErrorType: null,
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
        newArticlesErrorType: result.error?.type,
      ),
    );
  }

  Future<void> loadNewVideos() async {
    emit(
      state.copyWith(
        newVideosStatus: NewVideosStatus.loading,
        newVideosErrorType: null,
      ),
    );

    final result = await _mediaRepository.getNewVideos();

    if (result.isSuccess) {
      emit(
        state.copyWith(
          newVideosStatus: NewVideosStatus.success,
          newVideos: result.data ?? [],
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        newVideosStatus: NewVideosStatus.failure,
        newVideos: const [],
        newVideosErrorType: result.error?.type,
      ),
    );
  }
}
