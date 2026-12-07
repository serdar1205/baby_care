import 'package:baby_care/core/result/api_result.dart';

import 'banner_datasource.dart';
import 'banner_model.dart';

class BannerRepository {
  final BannerRemoteDataSource remote;

  BannerRepository(this.remote);

  Future<ApiResult<List<BannerModel>>> getBanners(String type) {
    return remote.getBanners(type);
  }
}
