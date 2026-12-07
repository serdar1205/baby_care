import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  final FlutterSecureStorage storage;

  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';
  static const _langKey = 'lang';

  SecureStorage(this.storage);

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await storage.write(key: _accessKey, value: accessToken);
    await storage.write(key: _refreshKey, value: refreshToken);
  }

  Future<String?> getAccessToken() => storage.read(key: _accessKey);

  Future<String?> getRefreshToken() => storage.read(key: _refreshKey);

  Future<bool> isTokenAvailable() async {
    String? token = await storage.read(key: _accessKey);
    return Future.value((token != null));
  }

  Future<void> clearTokens() async {
    await storage.delete(key: _accessKey);
    await storage.delete(key: _refreshKey);
  }

  Future<String?> getLanguage() async {
    return await storage.read(key: _langKey);
  }

  Future<void> setLanguage(String languageCode) async {
    await storage.write(key: _langKey, value: languageCode);
  }

  Future<void> clearLanguage() async {
    await storage.delete(key: _langKey);
  }

  Future<void> setLanguageSelected(bool value) =>
      storage.write(key: 'lang_selected', value: value.toString());

  Future<bool> isLanguageSelected() async =>
      (await storage.read(key: 'lang_selected')) == 'true';
}
