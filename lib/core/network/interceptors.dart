import 'package:dio/dio.dart';
import '../storage/secure_storage.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
class AuthInterceptor extends Interceptor {
  final Dio dio;
  final SecureStorage secureStorage;

  AuthInterceptor({
    required this.dio,
    required this.secureStorage,
  });

  @override
  void onRequest(
      RequestOptions options,
      RequestInterceptorHandler handler,
      ) async {
    final accessToken = await secureStorage.getAccessToken();

    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    String languageCode = await secureStorage.getLanguage() ?? 'tr';

    if (languageCode == 'tr') {
      languageCode = 'tk';
    }

    // final lang = await secureStorage.getLanguage();
    options.headers['Lang'] = languageCode;

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // предотвращаем бесконечный цикл
    if (err.requestOptions.path.contains('/auth/refresh')) {
      handler.next(err);
      return;
    }

    if (err.response?.statusCode == 401) {
      try {
        final refreshToken = await secureStorage.getRefreshToken();
        if (refreshToken == null) {
          handler.next(err);
          return;
        }

        final response = await dio.post(
          '/auth/refresh',
          data: {'refreshToken': refreshToken},
        );

        final newAccessToken = response.data['data']['token'];

        await secureStorage.saveTokens(
          accessToken: newAccessToken,
          refreshToken: refreshToken,
        );

        final requestOptions = err.requestOptions;
        requestOptions.headers['Authorization'] =
        'Bearer $newAccessToken';

        final clonedResponse = await dio.fetch(requestOptions);
        handler.resolve(clonedResponse);
        return;
      } catch (_) {
        await secureStorage.clearTokens();
      }
    }

    handler.next(err);
  }
}
