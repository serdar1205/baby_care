import 'package:baby_care/features/articles/data/articles_repository.dart';
import 'package:baby_care/features/articles/data/models/article_details_dto.dart';
import 'package:baby_care/features/articles/data/models/category_feed.dart';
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
      final page = result.data;
      final items = page?.articles ?? [];
      final banners = page?.banners ?? const <CategoryBannerModel>[];
      if (items.isEmpty && banners.isEmpty) {
        emit(const ArticlesEmpty());
      } else {
        emit(ArticlesLoaded(items: items, banners: banners));
      }
    } else {
      emit(ArticlesError(result.error?.message ?? 'Error'));
    }
  }
}
