import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'article_details_state.dart';

class ArticleDetailsCubit extends Cubit<ArticleDetailsState> {
  ArticleDetailsCubit() : super(ArticleDetailsInitial());
}
