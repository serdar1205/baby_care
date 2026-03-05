import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/features/articles/data/articles_repository.dart';
import 'package:baby_care/features/articles/data/models/category_dto.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'article_category_state.dart';

class ArticleCategoriesCubit extends Cubit<ArticleCategoriesState> {
  final ArticlesRepository repository;

  ArticleCategoriesCubit(this.repository) : super(ArticleCategoriesInitial());

  Future<void> loadArticleCategories() async {
    emit(ArticleCategoriesLoading());

    final result = await repository.getArticleCategories();

    if (result.isSuccess) {
      // ВАЖНО: предполагаем что remote возвращает List<CategoryModel>
      final categories = result.data as List<ArticleCategoryModel>;

      emit(ArticleCategoriesLoaded(categories));
    } else {
      emit(ArticleCategoriesError(result.error?.type));
    }
  }
}
