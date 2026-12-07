import 'package:baby_care/core/network/content_access.dart';
import 'package:baby_care/core/result/api_error.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('401 with a token refreshes once', () {
    final decision = decideContentAccess(
      statusCode: 401,
      hadAccessToken: true,
      alreadyRetried: false,
      isRefreshCall: false,
      isArticleContent: true,
    );
    expect(decision.refresh, isTrue);
    expect(decision.login, isFalse);
    expect(decision.paywall, isFalse);
  });

  test('401 after refresh sends the user to login and drops the session', () {
    final decision = decideContentAccess(
      statusCode: 401,
      hadAccessToken: true,
      alreadyRetried: true,
      isRefreshCall: false,
      isArticleContent: true,
    );
    expect(decision.refresh, isFalse);
    expect(decision.login, isTrue);
    expect(decision.dropSession, isTrue);
  });

  test(
    'guest 401 on article content opens login without dropping a session',
    () {
      final decision = decideContentAccess(
        statusCode: 401,
        hadAccessToken: false,
        alreadyRetried: false,
        isRefreshCall: false,
        isArticleContent: true,
      );
      expect(decision.login, isTrue);
      expect(decision.dropSession, isFalse);
      expect(decision.refresh, isFalse);
    },
  );

  test('guest 401 outside article content does not redirect', () {
    final decision = decideContentAccess(
      statusCode: 401,
      hadAccessToken: false,
      alreadyRetried: false,
      isRefreshCall: false,
      isArticleContent: false,
    );
    expect(decision.login, isFalse);
    expect(decision.paywall, isFalse);
    expect(decision.refresh, isFalse);
  });

  test('403 outside article content is left to the caller', () {
    final decision = decideContentAccess(
      statusCode: 403,
      hadAccessToken: false,
      alreadyRetried: false,
      isRefreshCall: false,
      isArticleContent: false,
    );
    expect(decision.paywall, isFalse);
    expect(decision.login, isFalse);
  });

  test('subscription and unauthenticated messages are access denials', () {
    expect(
      accessDenialFor(message: 'Unauthenticated.')?.type,
      ApiErrorType.unauthorized,
    );
    expect(
      accessDenialFor(message: 'Требуется активная подписка.')?.type,
      ApiErrorType.forbidden,
    );
    expect(accessDenialFor(message: 'OK'), isNull);
  });

  test('403 opens the paywall', () {
    final decision = decideContentAccess(
      statusCode: 403,
      hadAccessToken: true,
      alreadyRetried: false,
      isRefreshCall: false,
      isArticleContent: true,
    );
    expect(decision.paywall, isTrue);
    expect(decision.login, isFalse);
    expect(decision.refresh, isFalse);
  });

  test('roots lock is hidden only for an active subscription', () {
    expect(
      rootsCategoryShowsLock(isAuthenticated: false, isSubscribed: false),
      isTrue,
    );
    expect(
      rootsCategoryShowsLock(isAuthenticated: true, isSubscribed: false),
      isTrue,
    );
    expect(
      rootsCategoryShowsLock(isAuthenticated: true, isSubscribed: true),
      isFalse,
    );
  });

  test(
    'article content paths include main, roots, detail and new articles',
    () {
      expect(isArticleContentPath('/v2/article-categories/main'), isTrue);
      expect(isArticleContentPath('/v2/article-categories/roots'), isTrue);
      expect(isArticleContentPath('/v2/articles/12'), isTrue);
      expect(isArticleContentPath('/articles/3/like'), isTrue);
      expect(isArticleContentPath('/new-articles'), isTrue);
      expect(isArticleContentPath('/profile'), isFalse);
      expect(isArticleContentPath('/media-files/1'), isFalse);
    },
  );
}
