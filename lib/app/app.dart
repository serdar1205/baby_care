import 'package:baby_care/core/states/language_cubit.dart';
import 'package:baby_care/core/ui/routes/app_router.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/theme/app_theme.dart';
import 'package:baby_care/features/articles/presentation/state/article_subcategory/article_sub_category_cubit.dart';
import 'package:baby_care/features/articles/presentation/state/articles/articles_cubit.dart';
import 'package:baby_care/features/auth/presentation/state/auth/auth_bloc.dart';
import 'package:baby_care/features/banner/banner_cubit/banner_cubit.dart';
import 'package:baby_care/features/home/presentation/state/home_cubit.dart';
import 'package:baby_care/features/media/presentation/state/media_cubit.dart';
import 'package:baby_care/features/profile/presentation/state/profile_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:go_router/go_router.dart';

import '../features/articles/presentation/state/article_category/article_category_cubit.dart';
import 'locator.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LanguageCubit>(
          create: (context) => locator<LanguageCubit>(),
        ),
        BlocProvider<AuthBloc>(create: (context) => locator<AuthBloc>()),
        BlocProvider<ArticleCategoriesCubit>(
          create: (context) => locator<ArticleCategoriesCubit>(),
        ),
        BlocProvider<ArticleSubCategoryCubit>(
          create: (context) => locator<ArticleSubCategoryCubit>(),
        ),
        BlocProvider<ArticlesCubit>(
          create: (context) => locator<ArticlesCubit>(),
        ),
        BlocProvider<ProfileCubit>(
          create: (context) => locator<ProfileCubit>(),
        ),
        BlocProvider<BannerCubit>(create: (context) => locator<BannerCubit>()),
        BlocProvider<HomeCubit>(create: (context) => locator<HomeCubit>()),
        BlocProvider<MediaCubit>(create: (context) => locator<MediaCubit>()),
      ],
      child: Builder(
        builder: (context) {
          final locale = context.select((LanguageCubit cubit) => cubit.state);

          return MaterialApp.router(
            theme: AppTheme.light(),
            routerConfig: AppRouter.router,
            debugShowCheckedModeBanner: false,
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          );
        },
      ),
    );
  }
}

class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navigationShell.currentIndex,
        onTap: _onTap,
        backgroundColor: AppColors.card,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textHint,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_rounded),
            label: l10n.home_title,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.article_rounded),
            label: l10n.articles_title,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.music_note_sharp),
            label: l10n.media_title,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_rounded),
            label: l10n.profile,
          ),
        ],
      ),
    );
  }
}
