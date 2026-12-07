import 'package:baby_care/core/result/api_error.dart';

/// Set on a request when the screen shows login or paywall itself.
const skipAccessPromptExtraKey = 'skip_access_prompt';

/// How the HTTP layer should react to an article-content status code.
class ContentAccessDecision {
  const ContentAccessDecision({
    this.refresh = false,
    this.login = false,
    this.paywall = false,
    this.dropSession = false,
  });

  /// Access token was sent and has not been refreshed yet.
  final bool refresh;

  /// Show the login screen (guest, or session could not be restored).
  final bool login;

  /// Logged-in user without an active subscription.
  final bool paywall;

  /// Clear stored tokens before asking the user to sign in again.
  final bool dropSession;
}

bool isArticleContentPath(String path) {
  final normalized = path.split('?').first;
  return normalized.contains('/article-categories/') ||
      normalized.contains('/articles') ||
      normalized.endsWith('/new-articles');
}

bool hadAccessToken(Map<String, dynamic> headers) {
  final value = headers['Authorization'];
  if (value is! String) return false;
  const prefix = 'Bearer ';
  return value.startsWith(prefix) && value.length > prefix.length;
}

ContentAccessDecision decideContentAccess({
  required int? statusCode,
  required bool hadAccessToken,
  required bool alreadyRetried,
  required bool isRefreshCall,
  required bool isArticleContent,
}) {
  if (statusCode == 403 && isArticleContent) {
    return const ContentAccessDecision(paywall: true);
  }
  if (statusCode != 401) {
    return const ContentAccessDecision();
  }
  if (isRefreshCall) {
    return const ContentAccessDecision(login: true, dropSession: true);
  }
  if (hadAccessToken && !alreadyRetried) {
    return const ContentAccessDecision(refresh: true);
  }
  final promptLogin = hadAccessToken || isArticleContent;
  return ContentAccessDecision(login: promptLogin, dropSession: hadAccessToken);
}

bool isContentAccessError(ApiErrorType? type) {
  return type == ApiErrorType.unauthorized || type == ApiErrorType.forbidden;
}

/// 401/403, or a body message that means the same thing.
ApiError? accessDenialFor({int? statusCode, String? message}) {
  final text = message?.toLowerCase() ?? '';
  final unauthenticated = statusCode == 401 || text.contains('unauthenticated');
  final subscription =
      statusCode == 403 ||
      text.contains('подписк') ||
      text.contains('subscription') ||
      text.contains('agza');
  if (unauthenticated) {
    return ApiError(
      message: message ?? 'Unauthorized',
      type: ApiErrorType.unauthorized,
      statusCode: statusCode ?? 401,
    );
  }
  if (subscription) {
    return ApiError(
      message: message ?? 'Forbidden',
      type: ApiErrorType.forbidden,
      statusCode: statusCode ?? 403,
    );
  }
  return null;
}

/// Visual lock for `/roots` categories. The server still decides access.
bool rootsCategoryShowsLock({
  required bool isAuthenticated,
  required bool isSubscribed,
}) {
  return !isAuthenticated || !isSubscribed;
}
