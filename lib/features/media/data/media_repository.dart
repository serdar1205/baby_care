import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/features/media/data/models/media_category_model.dart';

import 'media_datasource.dart';

class MediaRepository {
  final MediaRemoteDataSource remote;

  MediaRepository(this.remote);

  Future<ApiResult<List<MediaCategoryModel>>> getMediaCategories(String type) {
    return remote.getMediaCategories(type);
  }
}
