import 'package:baby_care/features/articles/data/articles_repository.dart';
import 'package:baby_care/features/articles/data/models/article_details_dto.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'article_details_state.dart';


class ArticleDetailsCubit extends Cubit<ArticleDetailsState> {
  final ArticlesRepository repository;

  ArticleDetailsCubit(this.repository) : super(const ArticleDetailsInitial());

  Future<void> load(int id) async {
    emit(const ArticleDetailsLoading());

    final result = await repository.getArticleDetails(id);

    if (result.isSuccess) {
      final article = result.data;
      if (article == null) {
        emit(const ArticleDetailsError('Empty response'));
        return;
      }
      emit(ArticleDetailsLoaded(article));
      return;
    }

    final err = result.error;


    emit(ArticleDetailsError(err?.message ?? 'Error'));
  }
}