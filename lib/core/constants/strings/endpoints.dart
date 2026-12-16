class ApiEndpoints {
  // static const baseUrl = 'http://192.168.31.157:8000/api';
  static const baseUrl = 'https://babejigiminidegi.com.tm/api';
  static const register = '/register';
  static const login = '/login';
  static const refresh = '/refresh';
  static const appVersion = '/v2/app-version';
  static const appSettings = '/v2/app-settings';
  static const requestOtp = '/v2/auth/request-otp';
  static const verifyOtp = '/v2/auth/verify-otp';

  static const logout = '/logout';
  static const profile = '/profile';

  /// Returns a URL to open in a WebView for card checkout (JSON shape parsed in app).
  static const subscriptionCardCheckout = '/subscription/payment-url';
  static const subscriptionPaymentInitiate = '/payment/initiate';
  static const promoCodeRedeem = '/promo-codes/redeem';
  static String paymentStatus(int paymentId) => '/payment/$paymentId/status';
  static const subscriptionPlans = '/subscription-plans';
  static const rootCategories = '/v2/article-categories/roots';
  static const mainCategories = '/v2/article-categories/main';
  static const newArticles = '/new-articles';
  static const newVideos = '/new-media-videos';

  static String articleSubCategories(int id) =>
      '/v2/article-categories/$id/children';

  static String categoryBanners(int id) => '/v2/article-categories/$id/banners';

  static String articles(int id) => '/v2/articles?category_id=$id';
  static String articleDetail(int id) => '/v2/articles/$id';
  static String articleLike(int id) => '/articles/$id/like';
  static String articleRead(int id) => '/articles/$id/read';
  static String articleSearch(String q) =>
      '/v2/articles/search?q=${Uri.encodeQueryComponent(q)}';
  static String banners(String type) => '/slides?type=$type';

  static String mediaItem(int id) => '/media-files/$id';
  static String mediaFileLike(int id) => '/media-files/$id/like';

  static String mediaCategories(String type) => '/media/categories?type=$type';
  static String mediaFiles(
    int categoryMediaId, {
    int page = 1,
    int perPage = 15,
  }) =>
      '/media-files?category_media_id=$categoryMediaId&page=$page&per_page=$perPage';
}
