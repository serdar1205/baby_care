import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  final SharedPreferences _sharedPreferences;

  AppPreferences(this._sharedPreferences);

  Future<String> getLanguage() async {
    return (_sharedPreferences.getString('Lang')) ?? 'ru';
  }

  Future<void> setLanguage(String lang) async {
    await _sharedPreferences.setString('Lang', lang);
  }


}
