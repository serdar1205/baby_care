import 'package:baby_care/core/network/content_access.dart';
import 'package:baby_care/core/ui/app_scaffold.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_skeleton.dart';
import 'package:baby_care/features/articles/data/models/category_dto.dart';
import 'package:baby_care/features/articles/presentation/content_access_prompt.dart';
import 'package:baby_care/features/articles/presentation/state/article_category/article_category_cubit.dart';
import 'package:baby_care/features/articles/presentation/widgets/articles_view_mode.dart';
import 'package:baby_care/features/articles/presentation/widgets/category_feed_list.dart';
import 'package:baby_care/features/auth/presentation/state/auth/auth_bloc.dart';
import 'package:baby_care/features/home/presentation/state/home_cubit.dart';
import 'package:baby_care/features/profile/presentation/state/profile_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:baby_care/l10n/error_message_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ArticlesCategoryPage extends StatefulWidget {
  const ArticlesCategoryPage({super.key});

  @override
  State<ArticlesCategoryPage> createState() => _ArticlesCategoryPageState();
}

class _ArticlesCategoryPageState extends State<ArticlesCategoryPage> {
  @override
  void initState() {
    super.initState();
    context.read<ArticleCategoriesCubit>().loadArticleCategories();
    final homeState = context.read<HomeCubit>().state;
    if (homeState.mainFeed.isEmpty &&
        homeState.mainCategoriesStatus != MainCategoriesStatus.loading) {
      context.read<HomeCubit>().loadMainCategories();
    }
  }

  bool _profileIsSubscribed(BuildContext context) {
    final profile = context.watch<ProfileCubit>().state;
    return profile is ProfileLoaded && profile.user.isSubscribed;
  }

  void _openCategory(
    BuildContext context,
    ArticleCategoryModel item, {
    required bool locked,
  }) {
    if (locked) {
      showBlockedContentPrompt(context);
      return;
    }
    if (item.hasSubCat) {
      context.push(
        '/sections/${item.id}?title=${Uri.encodeComponent(item.title)}',
      );
    } else {
      context.push(
        '/articles?categoryId=${item.id}&title=${Uri.encodeComponent(item.title)}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final rootsLocked = rootsCategoryShowsLock(
      isAuthenticated: context.watch<AuthBloc>().state is Authenticated,
      isSubscribed: _profileIsSubscribed(context),
    );
    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([
          context.read<ArticleCategoriesCubit>().loadArticleCategories(),
          context.read<HomeCubit>().loadMainCategories(),
        ]);
      },
      child: AppScaffold(
        title: AppLocalizations.of(context)!.articles_category_title,
        child: BlocBuilder<ArticleCategoriesCubit, ArticleCategoriesState>(
          builder: (context, state) {
            if (state is ArticleCategoriesLoading) {
              return const ShimmerGridPlaceholder(
                childAspectRatio: ArticlesViewLayout.gridChildAspectRatio,
              );
            }

            if (state is ArticleCategoriesError) {
              final l10n = AppLocalizations.of(context)!;
              return Center(child: Text(l10n.errorForType(state.errorType)));
            }

            if (state is ArticleCategoriesLoaded) {
              return CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  CategoryFeedSliver(
                    items: state.items,
                    locked: rootsLocked,
                    onCategoryTap: (item) =>
                        _openCategory(context, item, locked: rootsLocked),
                  ),
                  _mainCategoriesFooter(context),
                ],
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }

  Widget _mainCategoriesFooter(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, homeState) {
        if (homeState.mainCategoriesStatus == MainCategoriesStatus.loading &&
            homeState.mainFeed.isEmpty) {
          return const SliverToBoxAdapter(
            child: ShimmerGridPlaceholder(
              itemCount: 4,
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              spacing: ArticlesViewLayout.gridSpacing,
              childAspectRatio: ArticlesViewLayout.gridChildAspectRatio,
              shrinkWrap: true,
            ),
          );
        }

        if (homeState.mainCategoriesStatus == MainCategoriesStatus.failure &&
            homeState.mainFeed.isEmpty) {
          final l10n = AppLocalizations.of(context)!;
          final text = homeState.mainCategoriesErrorType != null
              ? l10n.errorForType(homeState.mainCategoriesErrorType)
              : l10n.error_load_categories;

          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Text(
                  text,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ),
          );
        }

        if (homeState.mainFeed.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }

        return CategoryFeedSliver(
          items: homeState.mainFeed,
          onCategoryTap: (item) => _openCategory(context, item, locked: false),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        );
      },
    );
  }
}
