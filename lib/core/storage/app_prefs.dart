import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  final SharedPreferences _sharedPreferences;

  AppPreferences(this._sharedPreferences);

  final _boardingScreen = "_boardingScreen";
  final _articlesViewMode = "_articlesViewMode";
  final _seasonalTheme = "_seasonalTheme";

  Future<void> setOnBoardingScreenViewed() async {
    _sharedPreferences.setBool(_boardingScreen, true);
  }

  Future<bool> isOnBoardingScreenViewed() async {
    return _sharedPreferences.getBool(_boardingScreen) ?? false;
  }

  String articlesViewMode() {
    return _sharedPreferences.getString(_articlesViewMode) ?? 'list';
  }

  Future<void> setArticlesViewMode(String mode) {
    return _sharedPreferences.setString(_articlesViewMode, mode);
  }

  /// Last seasonal theme value received from `/v2/app-settings`, as sent by
  /// the backend (e.g. `new_year`). Null until the first successful fetch.
  String? seasonalTheme() {
    return _sharedPreferences.getString(_seasonalTheme);
  }

  Future<void> setSeasonalTheme(String value) {
    return _sharedPreferences.setString(_seasonalTheme, value);
  }
}
