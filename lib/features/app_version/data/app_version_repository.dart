import 'package:baby_care/core/constants/store_urls.dart';
import 'package:baby_care/core/result/api_result.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'app_version_api.dart';
import 'models/app_version_dto.dart';

class AppVersionRepository {
  AppVersionRepository(this._api);

  final AppVersionApi _api;

  Future<ApiResult<AppVersionInfo>> checkCurrent() async {
    final info = await PackageInfo.fromPlatform();
    return _api.check(
      platform: StoreUrls.platformName(),
      version: info.version,
    );
  }
}
