import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/features/articles/data/articles_repository.dart';
import 'package:baby_care/features/articles/data/models/category_dto.dart';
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
      // ВАЖНО: предполагаем что remote возвращает List<CategoryModel>
      final categories = result.data as List<ArticleCategoryModel>;

      emit(ArticleSubCategoriesLoaded(categories));
    } else {
      emit(ArticleSubCategoriesError(result.error?.type));
    }
  }
}
