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

    final feedFuture = repository.getArticleSubCategories(id);
    final bannersFuture = repository.getCategoryBanners(id);
    final result = await feedFuture;
    final bannersResult = await bannersFuture;

    if (result.isSuccess) {
      final feed = result.data ?? const CategoryFeedResponse(items: []);
      final intro = bannersResult.isSuccess ? bannersResult.data : null;
      emit(
        ArticleSubCategoriesLoaded(
          CategoryFeedResponse(
            items: feed.items,
            banners: intro != null && intro.banners.isNotEmpty
                ? intro.banners
                : feed.banners,
            description: intro != null && intro.description.isNotEmpty
                ? intro.description
                : feed.description,
          ),
        ),
      );
    } else {
      emit(ArticleSubCategoriesError(result.error?.type));
    }
  }
}
