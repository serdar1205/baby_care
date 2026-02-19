import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  final FlutterSecureStorage storage;

  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';

  SecureStorage(this.storage);

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await storage.write(key: _accessKey, value: accessToken);
    await storage.write(key: _refreshKey, value: refreshToken);
  }

  Future<String?> getAccessToken() =>
      storage.read(key: _accessKey);

  Future<String?> getRefreshToken() =>
      storage.read(key: _refreshKey);

  Future<bool> isTokenAvailable() async {
    String? token = await storage.read(key: _accessKey);
    return Future.value((token != null));
  }

  Future<void> clearTokens() async {
    await storage.deleteAll();
  }


  Future<String?> getLanguage() =>
      storage.read(key: 'Lang');

  Future<String?> setLanguage() =>
      storage.read(key: 'Lang');



}
