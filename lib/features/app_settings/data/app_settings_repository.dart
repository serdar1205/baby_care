import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/core/storage/app_prefs.dart';

import 'app_settings_api.dart';
import 'models/app_settings.dart';

class AppSettingsRepository {
  AppSettingsRepository(this.api, this.prefs);

  final AppSettingsApi api;
  final AppPreferences prefs;

  /// Settings saved from the last successful fetch, so the seasonal effect can
  /// show at launch without waiting for the network. Only the theme is cached.
  AppSettings cached() {
    return AppSettings(theme: SeasonalTheme.fromApi(prefs.seasonalTheme()));
  }

  Future<ApiResult<AppSettings>> fetch() async {
    final result = await api.fetch();
    final settings = result.data;
    if (result.isSuccess && settings != null) {
      await prefs.setSeasonalTheme(settings.theme.apiValue);
    }
    return result;
  }
}
