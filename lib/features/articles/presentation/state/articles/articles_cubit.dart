import 'package:baby_care/core/result/api_error.dart';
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

    final articlesFuture = repository.getArticles(categoryId);
    final bannersFuture = repository.getCategoryBanners(categoryId);
    final result = await articlesFuture;
    final bannersResult = await bannersFuture;

    if (result.isSuccess) {
      final page = result.data;
      final items = page?.articles ?? [];
      final intro = bannersResult.isSuccess ? bannersResult.data : null;
      final banners = intro != null && intro.banners.isNotEmpty
          ? intro.banners
          : (page?.banners ?? const <CategoryBannerModel>[]);
      final description = intro != null && intro.description.isNotEmpty
          ? intro.description
          : (page?.description ?? '');
      if (items.isEmpty && banners.isEmpty && description.isEmpty) {
        emit(const ArticlesEmpty());
      } else {
        emit(
          ArticlesLoaded(
            items: items,
            banners: banners,
            description: description,
          ),
        );
      }
    } else {
      emit(
        ArticlesError(
          result.error?.message ?? 'Error',
          errorType: result.error?.type,
        ),
      );
    }
  }
}
