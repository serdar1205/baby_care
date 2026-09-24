import 'package:baby_care/core/constants/strings/endpoints.dart';
import 'package:baby_care/core/network/auth_tokens.dart';
import 'package:baby_care/core/network/refresh_cordinator.dart';
import 'package:baby_care/core/storage/secure_storage.dart';
import 'package:baby_care/core/ui/routes/app_router.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required Dio dio,
    required SecureStorage secureStorage,
    required String baseUrl,
    RefreshCoordinator? coordinator,
    Dio? refreshDio,
  }) : _dio = dio,
       _storage = secureStorage,
       _lock = coordinator ?? RefreshCoordinator(),
       _refreshDio =
           refreshDio ??
           Dio(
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

  static const _retriedExtraKey = 'retried_after_refresh';

  final Dio _dio;
  final Dio _refreshDio;
  final SecureStorage _storage;
  final RefreshCoordinator _lock;

  bool _isRefreshRequest(RequestOptions options) =>
      options.path.endsWith(ApiEndpoints.refresh);

  static const _publicPaths = [
    ApiEndpoints.login,
    ApiEndpoints.register,
    ApiEndpoints.refresh,
    ApiEndpoints.appVersion,
    ApiEndpoints.requestOtp,
    ApiEndpoints.verifyOtp,
  ];

  bool _requiresAuth(RequestOptions options) {
    final path = options.path;
    return !_publicPaths.any(path.contains);
  }

  bool _alreadyRetried(RequestOptions options) =>
      options.extra[_retriedExtraKey] == true;

  Future<void> _redirectToLogin() async {
    final ctx = rootNavKey.currentContext;
    if (ctx == null) return;
    ctx.go(AppRoutes.login);
  }

  Future<void> _forceLogout() async {
    await _storage.clearTokens();
    await _redirectToLogin();
  }

  Future<Response<dynamic>> _retry(RequestOptions requestOptions) async {
    final token = await _storage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      requestOptions.headers['Authorization'] = 'Bearer $token';
    }
    requestOptions.extra[_retriedExtraKey] = true;
    return _dio.fetch(requestOptions);
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    String lang = (await _storage.getLanguage()) ?? 'tr';
    if (lang == 'tr') lang = 'tk';
    options.headers['Lang'] = lang;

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
    if (status != 401) {
      handler.next(err);
      return;
    }

    if (_isRefreshRequest(err.requestOptions)) {
      await _forceLogout();
      handler.next(err);
      return;
    }

    if (!_requiresAuth(err.requestOptions) ||
        _alreadyRetried(err.requestOptions)) {
      handler.next(err);
      return;
    }

    final refreshToken = await _storage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _forceLogout();
      handler.next(err);
      return;
    }

    if (_lock.isRefreshing) {
      final ok = await _lock.wait();
      if (!ok) {
        handler.next(err);
        return;
      }
      try {
        final response = await _retry(err.requestOptions);
        handler.resolve(response);
      } catch (_) {
        handler.next(err);
      }
      return;
    }

    _lock.start();

    try {
      final resp = await _refreshDio.post(
        ApiEndpoints.refresh,
        data: {'refresh_token': refreshToken},
        options: Options(headers: {'Authorization': 'Bearer $refreshToken'}),
      );

      final tokens = AuthTokens.tryParse(resp.data);
      if (tokens == null) {
        await _forceLogout();
        _lock.finish(false);
        handler.next(err);
        return;
      }

      await _storage.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken.isNotEmpty
            ? tokens.refreshToken
            : refreshToken,
      );
      _lock.finish(true);
    } catch (_) {
      await _forceLogout();
      _lock.finish(false);
      handler.next(err);
      return;
    }

    try {
      final response = await _retry(err.requestOptions);
      handler.resolve(response);
    } catch (_) {
      handler.next(err);
    }
  }
}
