import 'package:baby_care/app/app.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/feautures/articles/presentation/pages/article_page.dart';
import 'package:baby_care/feautures/articles/presentation/pages/category_details_page.dart';
import 'package:baby_care/feautures/articles/presentation/pages/category_page.dart';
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
                    const MaterialPage(child: SectionsPage()),
                routes: [
                  GoRoute(
                    path: ':sectionId',
                    pageBuilder: (context, state) {
                      final sectionId = state.pathParameters['sectionId']!;
                      final title =
                          state.uri.queryParameters['title'] ?? 'Bölüm';
                      return MaterialPage(
                        child: SectionGridPage(
                          sectionId: sectionId,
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
        builder: (context, state) => const AdditionalDataPage(),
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

// final goRouter = GoRouter(
//   initialLocation: AppRoutes.splash,
//   navigatorKey: rootNavKey,
//   routes: [
//     StatefulShellRoute.indexedStack(
//       builder: (context, state, navigationShell) {
//         return ScaffoldWithNestedNavigation(navigationShell: navigationShell);
//       },
//       branches: [
//         StatefulShellBranch(
//           navigatorKey: shellNavKey1,
//           routes: [
//             GoRoute(
//               path: AppRoutes.orderPage,
//               pageBuilder: (context, state) {
//                 return const NoTransitionPage(child: OrdersPage());
//               },
//             ),
//           ],
//         ),
//
//         StatefulShellBranch(
//           navigatorKey: shellNavKey2,
//           routes: [
//             GoRoute(
//               path: AppRoutes.financePage,
//               pageBuilder: (context, state) {
//                 return const NoTransitionPage(child: FinanceHomePage());
//               },
//             ),
//           ],
//         ),
//
//         StatefulShellBranch(
//           navigatorKey: shellNavKey4,
//           routes: [
//             GoRoute(
//               path: AppRoutes.chatPage,
//               pageBuilder: (context, state) {
//                 return const NoTransitionPage(child: ChatsListPage());
//               },
//             ),
//           ],
//         ),
//         StatefulShellBranch(
//           navigatorKey: shellNavKey3,
//           routes: [
//             GoRoute(
//               path: AppRoutes.projectsPage,
//               pageBuilder: (context, state) {
//                 return const NoTransitionPage(child: ProjectsPage());
//               },
//             ),
//           ],
//         ),
//
//
//         StatefulShellBranch(
//           navigatorKey: shellNavKey5,
//           routes: [
//             GoRoute(
//               path: AppRoutes.menuPage,
//               pageBuilder: (context, state) {
//                 return const NoTransitionPage(child: MenuPage());
//               },
//             ),
//           ],
//         ),
//       ],
//     ),
//
//     GoRoute(
//       path: AppRoutes.splash,
//       builder: (context, state) {
//         return SplashScreen();
//       },
//     ),
//     GoRoute(
//       path: AppRoutes.contactsPage,
//       builder: (context, state) {
//         return ContactsPage();
//       },
//     ),
//     GoRoute(
//       path: '${AppRoutes.orderDetails}/:id/:title',
//       builder: (context, state) {
//         final id = int.parse(state.pathParameters['id']!);
//         final title = state.pathParameters['title']!;
//
//         return OrderDetailsPage(id: id, title: title);
//       },
//     ),
//
//     GoRoute(
//       path: AppRoutes.transactions,
//       builder: (context, state) {
//         return TransactionsPage();
//       },
//     ),
//     GoRoute(
//       path: AppRoutes.editTransactions,
//       builder: (context, state) {
//         final id = state.extra as int? ?? 1;
//         return EditTransactionPage(id: id);
//       },
//     ),
//     GoRoute(
//       path: AppRoutes.createTransactions,
//       builder: (context, state) {
//         final id = state.extra as int? ?? 1;
//         return CreateTransactionPage();
//       },
//     ),
//
//     GoRoute(
//       path: AppRoutes.projectDetails,
//       builder: (context, state) {
//         final id = state.extra as int? ?? 1;
//
//         return ProjectDetailsPage(projectId: id,);
//       },
//     ),
//     GoRoute(
//       path: AppRoutes.createProject,
//       builder: (context, state) {
//         return CreateProjectPage();
//       },
//     ),
//     GoRoute(
//       path: AppRoutes.employeePage,
//       builder: (context, state) {
//         return EmployeesPage();
//       },
//     ),
//     GoRoute(
//       path: AppRoutes.cashbox,
//       builder: (context, state) {
//         return CashboxesPage();
//       },
//     ),
//     GoRoute(
//       path: AppRoutes.productsPage,
//       builder: (context, state) {
//         return ProductsPage();
//       },
//     ),
//     GoRoute(
//       path: AppRoutes.servicesPage,
//       builder: (context, state) {
//         return ServicesPage();
//       },
//     ),
//     GoRoute(
//       path: AppRoutes.warehousePage,
//       builder: (context, state) {
//         return WarehousePage();
//       },
//     ),
//     GoRoute(
//       path: AppRoutes.warehouseDetails,
//       builder: (context, state) {
//         return WarehouseDetails();
//       },
//     ),
//     GoRoute(
//       path: AppRoutes.chatPage,
//       builder: (context, state) {
//         return ChatMobileDemo(); //ChatPreviewPage();
//       },
//     ),
//     GoRoute(
//       path: AppRoutes.loginPage,
//       builder: (context, state) {
//         return LoginPage();
//       },
//     ),
//     GoRoute(
//       path: AppRoutes.cashboxListPage,
//       builder: (context, state) {
//         return CashboxListPage();
//       },
//     ),
//     GoRoute(
//       path: AppRoutes.currencyHistoryPage,
//       builder: (context, state) {
//         return CurrencyRateHistoryPage();
//       },
//     ),
//     GoRoute(
//       path: AppRoutes.profilePage,
//       builder: (context, state) {
//         return ProfilePage();
//       },
//     ),
//     GoRoute(
//       path: AppRoutes.switchCompanyPage,
//       builder: (context, state) {
//         return SwitchCompanyPage();
//       },
//     ),
//     GoRoute(
//       path: AppRoutes.createOrderPage,
//       builder: (context, state) {
//         return CreateOrderPage();
//       },
//     ),
//     GoRoute(
//       path: AppRoutes.companiesPage,
//       builder: (context, state) {
//         return CompaniesPage();
//       },
//     ),
//     GoRoute(
//       path: AppRoutes.newsPage,
//       builder: (context, state) {
//         return WhatsNewPage();
//       },
//     ),
//     GoRoute(
//       path: AppRoutes.supportPage,
//       builder: (context, state) {
//         return SupportPage();
//       },
//     ),
//   ],
// );
