import 'dart:async';

import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/features/articles/data/articles_repository.dart';
import 'package:baby_care/features/articles/data/models/article_details_dto.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'article_details_state.dart';

class ArticleDetailsCubit extends Cubit<ArticleDetailsState> {
  final ArticlesRepository repository;

  ArticleDetailsCubit(this.repository) : super(const ArticleDetailsInitial());

  void present(ArticleModel article, {bool trackRead = false}) {
    emit(ArticleDetailsLoaded(article));
    final id = article.id;
    if (trackRead && id != null) {
      unawaited(repository.recordRead(id));
    }
  }

  Future<void> load(int id, {bool trackRead = false}) async {
    emit(const ArticleDetailsLoading());

    final result = await repository.getArticleDetails(id);

    if (result.isSuccess) {
      final article = result.data;
      if (article == null) {
        emit(const ArticleDetailsError('Empty response'));
        return;
      }
      emit(ArticleDetailsLoaded(article));
      if (trackRead) {
        unawaited(repository.recordRead(id));
      }
      return;
    }

    final err = result.error;
    if (err?.type == ApiErrorType.unauthorized ||
        err?.type == ApiErrorType.forbidden) {
      emit(const ArticleDetailsUnauthorized());
      return;
    }
    emit(ArticleDetailsError(err?.message ?? 'Error'));
  }
}
