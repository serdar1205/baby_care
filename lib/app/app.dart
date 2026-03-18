import 'package:baby_care/core/connectivity/connectivity_cubit.dart';
import 'package:baby_care/core/states/language_cubit.dart';
import 'package:baby_care/core/ui/routes/app_router.dart';
import 'package:baby_care/core/ui/widgets/splash_background.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/features/subscriprion/presentation/pages/paywall_page.dart';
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
        BlocProvider<ConnectivityCubit>(
          create: (context) => locator<ConnectivityCubit>(),
        ),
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
            builder: (context, child) {
              final mediaQuery = MediaQuery.of(context);
              // фиксируем масштаб текста = 1.0, игнорируя настройки телефона
              final fixedMediaQuery = mediaQuery.copyWith(
                textScaler: const TextScaler.linear(1.0),
              );

              return MediaQuery(
                data: fixedMediaQuery,
                child: BlocBuilder<ConnectivityCubit, bool>(
                  builder: (context, isConnected) {
                    return Stack(
                      children: [
                        if (child != null) child,
                        if (!isConnected)
                          _OfflineBanner(overlayContext: context),
                      ],
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.overlayContext});

  final BuildContext overlayContext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(overlayContext);
    final message = l10n?.error_connection ?? 'No internet connection';
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Material(
        elevation: 4,
        color: AppColors.error,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.wifi_off, color: Colors.white, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    message,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Wraps [AppShell] and ensures profile is loaded when user is authenticated,
/// so subscription status is available for gating.
class ShellWithProfileLoad extends StatefulWidget {
  const ShellWithProfileLoad({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<ShellWithProfileLoad> createState() => _ShellWithProfileLoadState();
}

class _ShellWithProfileLoadState extends State<ShellWithProfileLoad> {
  bool _profileLoadTriggered = false;
  bool _postFrameCheckScheduled = false;

  void _loadProfileIfAuthenticated(BuildContext context) {
    if (_profileLoadTriggered) return;
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      _profileLoadTriggered = true;
      context.read<ProfileCubit>().load();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadProfileIfAuthenticated(context);
  }

  @override
  Widget build(BuildContext context) {
    // Schedule a one-time check after first frame so we catch auth that was
    // already Authenticated before the shell was built (e.g. on app restart).
    if (!_postFrameCheckScheduled) {
      _postFrameCheckScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _loadProfileIfAuthenticated(context);
      });
    }
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, authState) {
        _loadProfileIfAuthenticated(context);
      },
      child: AppShell(navigationShell: widget.navigationShell),
    );
  }
}

class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  Future<void> _onTap(BuildContext context, int index) async {
    if (index != 0) {
      final hasSubscribedAccess = await canAccessSubscribedContent(context);
      if (!context.mounted) return;

      if (!hasSubscribedAccess) {
        showPaywallBottomSheet(context);
        return;
      }
    }

    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SplashBackground(child: navigationShell),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => _onTap(context, index),
        backgroundColor: AppColors.bannerBackground,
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
