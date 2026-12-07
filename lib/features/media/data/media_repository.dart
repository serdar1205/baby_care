import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/features/media/data/models/media_category_model.dart';
import 'package:baby_care/features/media/data/models/media_file_model.dart';

import 'media_datasource.dart';

class MediaRepository {
  final MediaRemoteDataSource remote;

  MediaRepository(this.remote);

  Future<ApiResult<List<MediaCategoryModel>>> getMediaCategories(String type) {
    return remote.getMediaCategories(type);
  }

  Future<ApiResult<MediaFilesResponse>> getMediaFiles(
    int categoryMediaId, {
    int page = 1,
    int perPage = 15,
  }) {
    return remote.getMediaFiles(categoryMediaId, page: page, perPage: perPage);
  }

  Future<ApiResult<List<MediaFileModel>>> getNewVideos() {
    return remote.getNewVideos();
  }

  Future<ApiResult<MediaFileModel>> getMediaItem(int id) {
    return remote.getMediaItem(id);
  }

  Future<ApiResult<MediaLikeResponse>> toggleLike(int id) {
    return remote.toggleLike(id);
  }
}
