import 'package:baby_care/core/connectivity/connectivity_cubit.dart';
import 'package:baby_care/core/network/access_prompts.dart';
import 'package:baby_care/core/states/language_cubit.dart';
import 'package:baby_care/core/ui/routes/app_router.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/theme/app_theme.dart';
import 'package:baby_care/core/ui/widgets/splash_background.dart';
import 'package:baby_care/features/app_settings/data/models/app_settings.dart';
import 'package:baby_care/features/app_settings/presentation/state/app_settings_cubit.dart';
import 'package:baby_care/features/app_settings/presentation/widgets/seasonal_effects.dart';
import 'package:baby_care/features/articles/presentation/state/article_category/article_category_cubit.dart';
import 'package:baby_care/features/articles/presentation/state/article_subcategory/article_sub_category_cubit.dart';
import 'package:baby_care/features/articles/presentation/state/articles/articles_cubit.dart';
import 'package:baby_care/features/auth/presentation/state/auth/auth_bloc.dart';
import 'package:baby_care/features/auth/presentation/widgets/login_bottom_sheet.dart';
import 'package:baby_care/features/banner/banner_cubit/banner_cubit.dart';
import 'package:baby_care/features/home/presentation/state/home_cubit.dart';
import 'package:baby_care/features/media/presentation/state/media_cubit.dart';
import 'package:baby_care/features/profile/presentation/state/profile_cubit.dart';
import 'package:baby_care/features/subscriprion/presentation/pages/paywall_page.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'locator.dart';
import 'seasonal_effects_routes.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    _bindAccessPrompts();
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
        BlocProvider<AppSettingsCubit>(
          create: (context) => locator<AppSettingsCubit>()..load(),
          lazy: false,
        ),
      ],
      child: Builder(
        builder: (context) {
          final locale = context.select((LanguageCubit cubit) => cubit.state);

          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            routerConfig: AppRouter.router,
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.light(),
            themeMode: ThemeMode.light,
            builder: (context, child) {
              final media = MediaQuery.of(context);

              return MediaQuery(
                data: media.copyWith(
                  textScaler: const TextScaler.linear(1.0),
                  boldText: false,
                  highContrast: false,
                  disableAnimations: false,
                ),
                child: BlocBuilder<ConnectivityCubit, bool>(
                  builder: (context, isConnected) {
                    return Stack(
                      children: [
                        child ?? const SizedBox.shrink(),
                        const Positioned.fill(child: _SeasonalEffectsLayer()),
                        if (!isConnected) const _OfflineBanner(),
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

void _bindAccessPrompts() {
  AccessPrompts.showLogin ??= showLoginBottomSheet;
  AccessPrompts.showPaywall ??= showPaywallBottomSheet;
  AccessPrompts.onSessionDropped ??= () {
    final ctx = rootNavKey.currentContext;
    if (ctx == null || !ctx.mounted) return;
    ctx.read<AuthBloc>().add(InitialEvent());
  };
}

class _SeasonalEffectsLayer extends StatelessWidget {
  const _SeasonalEffectsLayer();

  @override
  Widget build(BuildContext context) {
    final routerDelegate = AppRouter.router.routerDelegate;

    return BlocListener<ConnectivityCubit, bool>(
      // The app may start offline; fetch the settings once we're back online.
      listenWhen: (wasConnected, isConnected) => !wasConnected && isConnected,
      listener: (context, _) =>
          context.read<AppSettingsCubit>().retryIfNeeded(),
      child: BlocSelector<AppSettingsCubit, AppSettings, SeasonalTheme>(
        selector: (settings) => settings.theme,
        builder: (context, theme) => ListenableBuilder(
          listenable: routerDelegate,
          builder: (context, _) => SeasonalEffects(
            theme: theme,
            isPaused: isSeasonalEffectHiddenOn(
              routerDelegate.currentConfiguration.uri,
            ),
          ),
        ),
      ),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                const Icon(Icons.wifi_off, color: Colors.white, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
    if (!_postFrameCheckScheduled) {
      _postFrameCheckScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _loadProfileIfAuthenticated(context);
      });
    }

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, authState) {
        if (authState is AuthInitial && _profileLoadTriggered) {
          setState(() => _profileLoadTriggered = false);
          return;
        }
        _loadProfileIfAuthenticated(context);
      },
      child: AppShell(
        navigationShell: widget.navigationShell,
        isAuthenticated: _profileLoadTriggered,
      ),
    );
  }
}

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.navigationShell,
    required this.isAuthenticated,
  });

  final StatefulNavigationShell navigationShell;
  final bool isAuthenticated;

  Future<void> _onTap(BuildContext context, int index) async {
    // Home and Articles are open. Category content inside Articles is gated.
    if (index == 0 || index == 1) {
      navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      );
      return;
    }

    // Profile: requires login only
    if (index == 3) {
      if (!isAuthenticated) {
        showPaywallBottomSheet(context);
        return;
      }
      navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      );
      return;
    }

    // Media requires a subscription
    final hasSubscribedAccess = await canAccessSubscribedContent(context);
    if (!context.mounted) return;

    if (!hasSubscribedAccess) {
      showPaywallBottomSheet(context);
      return;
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
        selectedFontSize: 12,
        unselectedFontSize: 12,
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
