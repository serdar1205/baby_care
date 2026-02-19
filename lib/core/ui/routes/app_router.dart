import 'package:baby_care/app/app.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/feautures/articles/presentation/pages/article_page.dart';
import 'package:baby_care/feautures/articles/presentation/pages/articles_category_page.dart';
import 'package:baby_care/feautures/articles/presentation/pages/subcategory_page.dart';
import 'package:baby_care/feautures/auth/presentation/pages/aditional_data_page.dart';
import 'package:baby_care/feautures/auth/presentation/pages/login_page.dart';
import 'package:baby_care/feautures/auth/presentation/pages/register.dart';
import 'package:baby_care/feautures/auth/presentation/pages/splash2.dart';
import 'package:baby_care/feautures/auth/presentation/pages/splash_screen.dart';
import 'package:baby_care/feautures/home/presentation/pages/home_page.dart';
import 'package:baby_care/feautures/media/presentation/pages/audio_page.dart';
import 'package:baby_care/feautures/media/presentation/pages/media_page.dart';
import 'package:baby_care/feautures/subscriprion/presentation/pages/payment_result_page.dart';
import 'package:baby_care/feautures/subscriprion/presentation/pages/subscription_page.dart';
import 'package:baby_care/feautures/user/presentation/page/user_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../feautures/articles/presentation/pages/article_detail_page.dart';
import '../../../feautures/media/presentation/pages/video_page.dart';
import '../../../feautures/profile/presentation/pages/profile_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash1,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          // 0) Главная
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                pageBuilder: (context, state) =>
                    const MaterialPage(child: HomePage()),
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
                          state.uri.queryParameters['title'] ?? 'Bölüm';
                      int id = int.parse(sectionId);

                      return MaterialPage(
                        child: SectionGridPage(
                          sectionId: id,
                          title: title,
                        ),
                      );
                    },
                  ),
                ],
              ),

              GoRoute(
                path: AppRoutes.articles,
                pageBuilder: (context, state) {
                  final categoryId =
                      state.uri.queryParameters['categoryId'] ?? '';
                  final title = state.uri.queryParameters['title'] ?? 'Makala';
                  return MaterialPage(
                    child: ArticlesListPage(
                      categoryId: categoryId,
                      title: title,
                    ),
                  );
                },
              ),

              GoRoute(
                path: AppRoutes.article,
                pageBuilder: (context, state) {
                  final id = state.pathParameters['id']!;
                  final title = state.uri.queryParameters['title'] ?? 'Makala';
                  return MaterialPage(
                    child: ArticlePage(articleId: id, title: title),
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
                        MaterialPage(child: VideoPage()),
                  ),
                  GoRoute(
                    path: AppRoutes.audio,
                    pageBuilder: (context, state) =>
                        const MaterialPage(child: AudioPage()),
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

      GoRoute(
        path: AppRoutes.splash1,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.splash2,
        builder: (context, state) => const Splash2Page(),
      ),
      GoRoute(path: AppRoutes.login, builder: (context, state) => LoginPage()),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.additionalDataPage,
        builder: (context, state) {
          final draft = state.extra as RegisterDraft;
          return AdditionalDataPage(draft: draft);
        },
      ),


      GoRoute(
        path: AppRoutes.user,
        builder: (context, state) => UserDetailsPage(),
      ),
      GoRoute(
        path: AppRoutes.subscription,
        builder: (context, state) => SubscriptionDetailsPage(),
      ),
      GoRoute(
        path: AppRoutes.payments,
        builder: (context, state) => PaymentsHistoryPage(),
      ),
    ],
  );
}
