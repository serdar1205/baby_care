import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/constants/strings/endpoints.dart';
import 'package:baby_care/core/network/access_prompts.dart';
import 'package:baby_care/core/network/auth_tokens.dart';
import 'package:baby_care/core/network/content_access.dart';
import 'package:baby_care/core/network/refresh_cordinator.dart';
import 'package:baby_care/core/storage/app_prefs.dart';
import 'package:baby_care/core/storage/secure_storage.dart';
import 'package:baby_care/core/ui/routes/app_router.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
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
  bool _promptOpen = false;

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

  void _redirectToLogin() {
    final ctx = rootNavKey.currentContext;
    if (ctx == null || !ctx.mounted) return;
    ctx.go(AppRoutes.login);
  }

  Future<void> _dropSession() async {
    await _storage.clearTokens();
    AccessPrompts.onSessionDropped?.call();
  }

  void _prompt(Future<void> Function(BuildContext context)? present) {
    if (_promptOpen) return;
    final ctx = rootNavKey.currentContext;
    if (ctx == null || !ctx.mounted || present == null) {
      if (present == null) _redirectToLogin();
      return;
    }
    _promptOpen = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = rootNavKey.currentContext;
      if (context == null || !context.mounted) {
        _promptOpen = false;
        return;
      }
      present(context).whenComplete(() => _promptOpen = false);
    });
  }

  Future<Response<dynamic>> _retry(RequestOptions requestOptions) async {
    final token = await _storage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      requestOptions.headers['Authorization'] = 'Bearer $token';
    }
    requestOptions.extra[_retriedExtraKey] = true;
    return _dio.fetch(requestOptions);
  }

  Future<bool> _tryRefresh(String refreshToken) async {
    if (_lock.isRefreshing) {
      return _lock.wait();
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
        _lock.finish(false);
        return false;
      }

      await _storage.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken.isNotEmpty
            ? tokens.refreshToken
            : refreshToken,
      );
      _lock.finish(true);
      return true;
    } catch (_) {
      _lock.finish(false);
      return false;
    }
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Prefer SharedPreferences; fall back to SecureStorage for older installs.
    String lang = 'tr';
    try {
      if (locator.isRegistered<AppPreferences>()) {
        lang = locator<AppPreferences>().languageCode();
      } else {
        lang = (await _storage.getLanguage()) ?? 'tr';
      }
    } catch (_) {
      lang = (await _storage.getLanguage()) ?? 'tr';
    }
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
    final options = err.requestOptions;
    final decision = decideContentAccess(
      statusCode: err.response?.statusCode,
      hadAccessToken: hadAccessToken(options.headers),
      alreadyRetried: _alreadyRetried(options),
      isRefreshCall: _isRefreshRequest(options),
      isArticleContent: isArticleContentPath(options.path),
    );

    if (decision.refresh) {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken != null && refreshToken.isNotEmpty) {
        final refreshed = await _tryRefresh(refreshToken);
        if (refreshed) {
          try {
            final response = await _retry(options);
            handler.resolve(response);
          } on DioException catch (retryError) {
            handler.next(retryError);
          } catch (_) {
            handler.next(err);
          }
          return;
        }
      }

      await _dropSession();
      if (options.extra[skipAccessPromptExtraKey] != true) {
        _prompt(AccessPrompts.showLogin);
      }
      handler.next(err);
      return;
    }

    if (decision.dropSession) {
      await _dropSession();
    }
    final skipPrompt = options.extra[skipAccessPromptExtraKey] == true;
    if (!skipPrompt && decision.login) {
      _prompt(AccessPrompts.showLogin);
    } else if (!skipPrompt && decision.paywall) {
      _prompt(AccessPrompts.showPaywall);
    }

    handler.next(err);
  }
}
