import 'package:baby_care/app/app.dart';
import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:baby_care/features/articles/data/articles_repository.dart';
import 'package:baby_care/features/articles/data/models/article_details_dto.dart';
import 'package:baby_care/features/articles/presentation/pages/article_list_page.dart';
import 'package:baby_care/features/articles/presentation/pages/articles_category_page.dart';
import 'package:baby_care/features/articles/presentation/pages/search_results_page.dart';
import 'package:baby_care/features/articles/presentation/pages/subcategory_page.dart';
import 'package:baby_care/features/articles/presentation/state/search/search_cubit.dart';
import 'package:baby_care/features/app_version/presentation/pages/force_update_page.dart';
import 'package:baby_care/features/auth/presentation/pages/language_selection_page.dart';
import 'package:baby_care/features/auth/presentation/pages/login_page.dart';
import 'package:baby_care/features/auth/presentation/pages/register.dart';
import 'package:baby_care/features/auth/presentation/pages/otp_page.dart';
import 'package:baby_care/features/auth/presentation/pages/splash2.dart';
import 'package:baby_care/features/auth/presentation/pages/splash_screen.dart';
import 'package:baby_care/features/home/presentation/pages/home_page.dart';
import 'package:baby_care/features/media/presentation/pages/audio_page.dart';
import 'package:baby_care/features/media/presentation/pages/audio_player_page.dart';
import 'package:baby_care/features/media/presentation/pages/video_player_page.dart';
import 'package:baby_care/features/media/presentation/pages/media_items_page.dart';
import 'package:baby_care/features/media/presentation/pages/media_page.dart';
import 'package:baby_care/features/media/presentation/state/media_files_cubit.dart';
import 'package:baby_care/features/subscriprion/presentation/pages/bank_transfer_payment_page.dart';
import 'package:baby_care/features/subscriprion/presentation/pages/payment_method_page.dart';
import 'package:baby_care/features/subscriprion/presentation/pages/payment_result_page.dart';
import 'package:baby_care/features/subscriprion/presentation/pages/subscription_checkout_webview_page.dart';
import 'package:baby_care/features/subscriprion/presentation/pages/subscription_page.dart';
import 'package:baby_care/features/subscriprion/presentation/state/subscription/subscription_cubit.dart';
import 'package:baby_care/features/subscriprion/presentation/state/subscription_card_checkout/subscription_card_checkout_cubit.dart';
import 'package:baby_care/features/user/presentation/page/user_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:baby_care/features/articles/presentation/pages/article_audio_player_page.dart';
import 'package:baby_care/features/articles/presentation/pages/article_detail_page.dart';
import '../../../features/media/presentation/pages/video_page.dart';
import '../../../features/profile/presentation/pages/profile_page.dart';

final GlobalKey<NavigatorState> rootNavKey = GlobalKey<NavigatorState>();

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash1,
    navigatorKey: rootNavKey,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ShellWithProfileLoad(navigationShell: navigationShell);
        },
        branches: [
          // 0) Главная
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                pageBuilder: (context, state) =>
                    const MaterialPage(child: HomePage()),
                routes: [
                  GoRoute(
                    path: 'search',
                    pageBuilder: (context, state) {
                      final q = state.uri.queryParameters['q'] ?? '';
                      return MaterialPage(
                        child: BlocProvider(
                          create: (_) =>
                              SearchCubit(locator<ArticlesRepository>())
                                ..search(q),
                          child: SearchResultsPage(query: q),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),

          // 1) Статьи (внутренний стек: sections -> section -> list -> article)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.sections,
                pageBuilder: (context, state) =>
                    const MaterialPage(child: ArticlesCategoryPage()),
                routes: [
                  GoRoute(
                    path: ':sectionId',
                    pageBuilder: (context, state) {
                      final sectionId = state.pathParameters['sectionId']!;
                      final title =
                          state.uri.queryParameters['title'] ??
                          AppLocalizations.of(context)!.section_fallback_title;
                      int id = int.parse(sectionId);

                      return MaterialPage(
                        child: SubcategoryPage(sectionId: id, title: title),
                      );
                    },
                    routes: [
                      // Nested under subcategory so back from the list
                      // returns to the subcategory, not the roots screen.
                      GoRoute(
                        path: 'articles',
                        pageBuilder: (context, state) {
                          final categoryId =
                              state.uri.queryParameters['categoryId'] ?? '';
                          final title =
                              state.uri.queryParameters['title'] ??
                              AppLocalizations.of(
                                context,
                              )!.article_fallback_title;
                          return MaterialPage(
                            child: ArticlesListPage(
                              categoryId: categoryId,
                              title: title,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),

              GoRoute(
                path: AppRoutes.articles,
                pageBuilder: (context, state) {
                  final categoryId =
                      state.uri.queryParameters['categoryId'] ?? '';
                  final title =
                      state.uri.queryParameters['title'] ??
                      AppLocalizations.of(context)!.article_fallback_title;
                  return MaterialPage(
                    child: ArticlesListPage(
                      categoryId: categoryId,
                      title: title,
                    ),
                  );
                },
              ),
            ],
          ),

          // 2) Media
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.media,
                pageBuilder: (context, state) =>
                    const MaterialPage(child: MediaPage()),
                routes: [
                  GoRoute(
                    path: AppRoutes.video,
                    pageBuilder: (context, state) =>
                        const MaterialPage(child: VideoPage()),
                    routes: [
                      GoRoute(
                        path: AppRoutes.mediaFiles,
                        pageBuilder: (context, state) {
                          final categoryId = int.parse(
                            state.pathParameters['categoryId']!,
                          );
                          final title =
                              state.uri.queryParameters['title'] ??
                              AppLocalizations.of(context)!.media_title;
                          return MaterialPage(
                            child: BlocProvider(
                              create: (_) => locator<MediaFilesCubit>(),
                              child: MediaItemsPage(
                                categoryId: categoryId,
                                title: title,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: AppRoutes.audio,
                    pageBuilder: (context, state) =>
                        const MaterialPage(child: AudioPage()),
                    routes: [
                      GoRoute(
                        path: AppRoutes.mediaFiles,
                        pageBuilder: (context, state) {
                          final categoryId = int.parse(
                            state.pathParameters['categoryId']!,
                          );
                          final title =
                              state.uri.queryParameters['title'] ??
                              AppLocalizations.of(context)!.media_title;
                          return MaterialPage(
                            child: BlocProvider(
                              create: (_) => locator<MediaFilesCubit>(),
                              child: MediaItemsPage(
                                categoryId: categoryId,
                                title: title,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: AppRoutes.audioPlayer,
                    parentNavigatorKey: rootNavKey,
                    pageBuilder: (context, state) {
                      final id = int.parse(state.pathParameters['id']!);
                      final listArgs = state.extra is AudioPlayerListArgs
                          ? state.extra! as AudioPlayerListArgs
                          : null;
                      return MaterialPage(
                        child: AudioPlayerPage(mediaId: id, listArgs: listArgs),
                      );
                    },
                  ),
                  GoRoute(
                    path: AppRoutes.videoPlayer,
                    parentNavigatorKey: rootNavKey,
                    pageBuilder: (context, state) {
                      final id = int.parse(state.pathParameters['id']!);
                      final listArgs = state.extra is AudioPlayerListArgs
                          ? state.extra! as AudioPlayerListArgs
                          : null;
                      return MaterialPage(
                        child: VideoPlayerPage(mediaId: id, listArgs: listArgs),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          // 3) Профиль
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                pageBuilder: (context, state) =>
                    const MaterialPage(child: ProfilePage()),
              ),
            ],
          ),
        ],
      ),

      // Above the tab shell so back restores the category/subcategory stack.
      GoRoute(
        path: AppRoutes.article,
        parentNavigatorKey: rootNavKey,
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          final title =
              state.uri.queryParameters['title'] ??
              AppLocalizations.of(context)!.article_fallback_title;
          final initialArticle = state.extra is ArticleModel
              ? state.extra! as ArticleModel
              : null;
          return MaterialPage(
            child: ArticlePage(
              articleId: id,
              title: title,
              initialArticle: initialArticle,
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.articleAudioPlayer,
        parentNavigatorKey: rootNavKey,
        pageBuilder: (context, state) {
          final args = state.extra! as ArticleAudioPlayerArgs;
          return MaterialPage(
            child: ArticleAudioPlayerPage(
              audioUrl: args.audioUrl,
              title: args.title,
            ),
          );
        },
      ),

      GoRoute(
        path: AppRoutes.splash1,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.splash2,
        builder: (context, state) => const Splash2Page(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.otp,
        builder: (context, state) {
          return OtpPage(
            phone: state.uri.queryParameters['phone'] ?? '',
            delivery: state.uri.queryParameters['delivery'] ?? 'sms',
            deliveryMessage: state.uri.queryParameters['message'],
          );
        },
      ),
      GoRoute(
        path: AppRoutes.forceUpdate,
        builder: (context, state) => const ForceUpdatePage(),
      ),

      GoRoute(
        path: AppRoutes.user,
        builder: (context, state) => UserDetailsPage(),
      ),
      GoRoute(
        path: AppRoutes.subscription,
        builder: (context, state) => BlocProvider(
          create: (_) => locator<SubscriptionCubit>()..loadPlans(),
          child: const SubscriptionDetailsPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.subscriptionPayment,
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => locator<SubscriptionCardCheckoutCubit>(),
            ),
            BlocProvider(
              create: (_) => locator<SubscriptionCubit>()..loadPlans(),
            ),
          ],
          child: const PaymentMethodPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.subscriptionPaymentWeb,
        builder: (context, state) {
          final extra = state.extra;
          final l10n = AppLocalizations.of(context)!;
          if (extra is! Uri) {
            return Scaffold(
              appBar: AppBar(title: Text(l10n.error_generic)),
              body: Center(child: Text(l10n.error_unknown)),
            );
          }
          return SubscriptionCheckoutWebViewPage(checkoutUri: extra);
        },
      ),
      GoRoute(
        path: AppRoutes.subscriptionPaymentTransfer,
        builder: (context, state) => BlocProvider(
          create: (_) => locator<SubscriptionCubit>()..loadPlans(),
          child: const BankTransferPaymentPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.payments,
        builder: (context, state) => PaymentsHistoryPage(),
      ),
      GoRoute(
        path: AppRoutes.language,
        builder: (_, __) => const LanguageSelectionPage(),
      ),
    ],
  );
}
