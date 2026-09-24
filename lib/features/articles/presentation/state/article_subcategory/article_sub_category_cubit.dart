import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/features/articles/data/articles_repository.dart';
import 'package:baby_care/features/articles/data/models/category_feed.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'article_sub_category_state.dart';

class ArticleSubCategoryCubit extends Cubit<ArticleSubCategoryState> {
  final ArticlesRepository repository;

  ArticleSubCategoryCubit(this.repository)
    : super(ArticleSubCategoriesLoading());

  Future<void> loadArticleCategories(int id) async {
    emit(ArticleSubCategoriesLoading());

    final result = await repository.getArticleSubCategories(id);

    if (result.isSuccess) {
      final feed = result.data ?? const CategoryFeedResponse(items: []);
      emit(ArticleSubCategoriesLoaded(feed));
    } else {
      emit(ArticleSubCategoriesError(result.error?.type));
    }
  }
}
