abstract final class AppRoutes {
  AppRoutes._();

  static const String splash1 = '/splash1';
  static const String splash2 = '/splash2';

  static const String login = '/login';
  static const String register = '/register';
  static const String otp = '/otp';
  static const String forceUpdate = '/force-update';

  static const String home = '/home';
  static const String search = 'search';

  // Статьи (ваш поток)
  static const String sections = '/sections';
  static const String section = '/sections/:sectionId';

  static const String articles = '/articles';
  static const String article = '/articles/:id';
  static const String articleAudioPlayer = '/play-article-audio';

  // Остальное
  static const String media = '/media';
  static const String mediaFiles = 'files/:categoryId';
  static const String audioPlayer = 'play-audio/:id';
  static const String videoPlayer = 'play-video/:id';
  static const String subscription = '/subscription';
  static const String subscriptionLanding = '/subscription/landing';
  static const String subscriptionPayment = '/subscription/payment';
  static const String subscriptionPaymentWeb = '/subscription/payment/web';
  static const String subscriptionPaymentTransfer =
      '/subscription/payment/transfer';
  static const String profile = '/profile';
  static const String contacts = '/contacts';
  static const String video = '/video';
  static const String audio = '/audio';
  static const String user = '/user';
  static const String payments = '/payments';
  static const String language = '/language';
  static const String paywall = '/paywall';
}
