import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/features/articles/data/articles_repository.dart';
import 'package:baby_care/features/articles/data/models/category_dto.dart';
import 'package:baby_care/features/articles/data/models/category_feed.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'article_category_state.dart';

class ArticleCategoriesCubit extends Cubit<ArticleCategoriesState> {
  final ArticlesRepository repository;

  ArticleCategoriesCubit(this.repository) : super(ArticleCategoriesInitial());

  Future<void> loadArticleCategoriesIfNeeded() async {
    if (state is ArticleCategoriesLoading || state is ArticleCategoriesLoaded) {
      return;
    }
    await loadArticleCategories();
  }

  Future<void> loadArticleCategories() async {
    emit(ArticleCategoriesLoading());

    final result = await repository.getArticleCategories();

    if (result.isSuccess) {
      final feed = result.data ?? const CategoryFeedResponse(items: []);
      emit(ArticleCategoriesLoaded(feed));
    } else {
      emit(ArticleCategoriesError(result.error?.type));
    }
  }
}
