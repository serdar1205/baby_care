import 'package:baby_care/core/network/refresh_cordinator.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:dio/dio.dart';
import '../storage/secure_storage.dart';
import 'package:go_router/go_router.dart';
import '../../core/ui/routes/app_router.dart';

class AuthInterceptor extends Interceptor {
  final Dio _dio; // основной dio
  final Dio _refreshDio; // отдельный dio для refresh
  final SecureStorage _storage;
  final RefreshCoordinator _lock;

  AuthInterceptor({
    required Dio dio,
    required SecureStorage secureStorage,
    required String baseUrl,
    RefreshCoordinator? coordinator,
  }) : _dio = dio,
       _storage = secureStorage,
       _lock = coordinator ?? RefreshCoordinator(),
       _refreshDio = Dio(
         BaseOptions(
           baseUrl: baseUrl,
           connectTimeout: const Duration(seconds: 20),
           receiveTimeout: const Duration(seconds: 20),
           sendTimeout: const Duration(seconds: 20),
           headers: const {
             'Content-Type': 'application/json',
             'Accept': 'application/json',
           },
         ),
       );

  bool _isRefreshRequest(RequestOptions o) => o.path.contains('/auth/refresh');

  bool _requiresAuth(RequestOptions o) {
    // если есть публичные эндпоинты — исключи их тут
    // пример:
    // if (o.path.contains('/api/register') || o.path.contains('/api/login')) return false;
    return true;
  }

  Future<void> _redirectToLogin() async {
    // закрываем текущий стек до auth
    final ctx = rootNavKey.currentContext;
    if (ctx == null) return;
    ctx.go(AppRoutes.login); // под свой путь
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Language header
    String lang = (await _storage.getLanguage()) ?? 'tr';
    if (lang == 'tr') lang = 'tk';
    options.headers['Lang'] = lang;

    // Auth header
    if (_requiresAuth(options)) {
      final token = await _storage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final status = err.response?.statusCode;

    // Не трогаем не-401
    if (status != 401) {
      handler.next(err);
      return;
    }

    // Если это refresh — значит refresh не удался → logout + redirect
    if (_isRefreshRequest(err.requestOptions)) {
      await _storage.clearTokens();
      await _redirectToLogin();
      handler.next(err);
      return;
    }

    // Если refreshToken отсутствует — logout + redirect
    final refreshToken = await _storage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _storage.clearTokens();
      await _redirectToLogin();
      handler.next(err);
      return;
    }

    // Если уже идёт refresh — ждём результат
    if (_lock.isRefreshing) {
      final ok = await _lock.wait();
      if (!ok) {
        handler.next(err);
        return;
      }
      // refresh успешен → повторяем оригинальный запрос с новым токеном
      try {
        final newToken = await _storage.getAccessToken();
        final ro = err.requestOptions;
        if (newToken != null && newToken.isNotEmpty) {
          ro.headers['Authorization'] = 'Bearer $newToken';
        }
        final response = await _dio.fetch(ro);
        handler.resolve(response);
        return;
      } catch (e) {
        handler.next(err);
        return;
      }
    }

    // Стартуем refresh единожды
    final completer = _lock.start();

    try {
      final resp = await _refreshDio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );

      // Подстрой под свой ответ сервера:
      // ты ранее писал: response.data['data']['token']
      final newAccessToken = resp.data?['data']?['token']?.toString();

      if (newAccessToken == null || newAccessToken.isEmpty) {
        await _storage.clearTokens();
        await _redirectToLogin();
        completer.complete(false);
        _lock.finish(false);
        handler.next(err);
        return;
      }

      await _storage.saveTokens(
        accessToken: newAccessToken,
        refreshToken: refreshToken,
      );

      _lock.finish(true);

      // Повторяем исходный запрос
      final ro = err.requestOptions;
      ro.headers['Authorization'] = 'Bearer $newAccessToken';

      final response = await _dio.fetch(ro);
      handler.resolve(response);
      return;
    } catch (_) {
      await _storage.clearTokens();
      await _redirectToLogin();
      _lock.finish(false);
      handler.next(err);
      return;
    }
  }
}

// class AuthInterceptor extends Interceptor {
//   final Dio dio;
//   final SecureStorage secureStorage;
//
//   AuthInterceptor({
//     required this.dio,
//     required this.secureStorage,
//   });
//
//   @override
//   void onRequest(
//       RequestOptions options,
//       RequestInterceptorHandler handler,
//       ) async {
//     final accessToken = await secureStorage.getAccessToken();
//
//     if (accessToken != null && accessToken.isNotEmpty) {
//       options.headers['Authorization'] = 'Bearer $accessToken';
//     }
//     String languageCode = await secureStorage.getLanguage() ?? 'tr';
//
//     if (languageCode == 'tr') {
//       languageCode = 'tk';
//     }
//
//     // final lang = await secureStorage.getLanguage();
//     options.headers['Lang'] = languageCode;
//
//     handler.next(options);
//   }
//
//   @override
//   void onError(DioException err, ErrorInterceptorHandler handler) async {
//     // предотвращаем бесконечный цикл
//     if (err.requestOptions.path.contains('/auth/refresh')) {
//       handler.next(err);
//       return;
//     }
//
//     if (err.response?.statusCode == 401) {
//       try {
//         final refreshToken = await secureStorage.getRefreshToken();
//         if (refreshToken == null) {
//           handler.next(err);
//           return;
//         }
//
//         final response = await dio.post(
//           '/auth/refresh',
//           data: {'refreshToken': refreshToken},
//         );
//
//         final newAccessToken = response.data['data']['token'];
//
//         await secureStorage.saveTokens(
//           accessToken: newAccessToken,
//           refreshToken: refreshToken,
//         );
//
//         final requestOptions = err.requestOptions;
//         requestOptions.headers['Authorization'] =
//         'Bearer $newAccessToken';
//
//         final clonedResponse = await dio.fetch(requestOptions);
//         handler.resolve(clonedResponse);
//         return;
//       } catch (_) {
//         await secureStorage.clearTokens();
//       }
//     }
//
//     handler.next(err);
//   }
// }
