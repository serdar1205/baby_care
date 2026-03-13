import 'package:baby_care/core/ui/app_scaffold.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/features/subscriprion/presentation/pages/paywall_page.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/search_widget.dart';
import 'package:baby_care/core/ui/widgets/shimmer_image.dart';
import 'package:baby_care/core/ui/widgets/shimmer_skeleton.dart';
import 'package:baby_care/features/articles/data/models/article_details_dto.dart';
import 'package:baby_care/features/articles/data/models/category_dto.dart';
import 'package:baby_care/features/articles/presentation/state/article_category/article_category_cubit.dart';
import 'package:baby_care/features/auth/presentation/state/auth/auth_bloc.dart';
import 'package:baby_care/features/banner/banner_cubit/banner_cubit.dart';
import 'package:baby_care/features/home/presentation/state/home_cubit.dart';
import 'package:baby_care/features/profile/presentation/state/profile_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:baby_care/l10n/error_message_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'home_banner.dart';

bool _isSubscribed(BuildContext context) {
  final authState = context.read<AuthBloc>().state;
  if (authState is! Authenticated) return false;
  final profileState = context.read<ProfileCubit>().state;
  if (profileState is! ProfileLoaded) return false;
  return profileState.user.isSubscribed;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppScaffold(
      title: l10n.app_name,
      child: RefreshIndicator(
        onRefresh: () async {
          final bannerCubit = context.read<BannerCubit>();
          final homeCubit = context.read<HomeCubit>();
          await bannerCubit.loadAll(['first', 'second', 'third']);
          await homeCubit.loadNewArticles();
          await homeCubit.loadMainCategories();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16),
              HomePageSearchWidget(
                searchCtrl: searchCtrl,
                hint: l10n.search_hint,
                onSearch: () {
                  final q = searchCtrl.text.trim();
                  if (q.isEmpty) return;
                  context.push(
                    '${AppRoutes.home}/${AppRoutes.search}?q=${Uri.encodeComponent(q)}',
                  );
                },
                onClear: () => searchCtrl.clear(),
              ),
              SizedBox(height: 10),
              SizedBox(height: 50, child: _QuickFiltersSection()),
              SizedBox(height: 20),
              _AdviceBanner(),
              SizedBox(height: 24),
              _PopularArticlesSection(),
              SizedBox(height: 10),
              _QuickTilesSection(),
              SizedBox(height: 20),
              // _MiniAdBanner(),
              BottomSliderWidget(),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickFiltersSection extends StatefulWidget {
  const _QuickFiltersSection();

  @override
  State<_QuickFiltersSection> createState() => _QuickFiltersSectionState();
}

class _QuickFiltersSectionState extends State<_QuickFiltersSection> {
  @override
  void initState() {
    super.initState();
    context.read<ArticleCategoriesCubit>().loadArticleCategories();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ArticleCategoriesCubit, ArticleCategoriesState>(
      builder: (context, state) {
        if (state is ArticleCategoriesLoading) {
          return const ShimmerHorizontalStripPlaceholder(height: 50);
        }
        if (state is ArticleCategoriesError) {
          final l10n = AppLocalizations.of(context)!;
          final text = l10n.errorForType(state.errorType);
          return SizedBox(
            height: 50,
            child: Center(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          );
        }
        final categories = state is ArticleCategoriesLoaded
            ? state.categories
            : <ArticleCategoryModel>[];
        if (categories.isEmpty) {
          return const SizedBox(height: 50);
        }
        return SizedBox(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            padding: const EdgeInsets.all(3),
            itemBuilder: (context, index) {
              final category = categories[index];
              return Padding(
                padding: const EdgeInsets.all(2),
                child: ActionChip(
                  padding: EdgeInsets.zero,
                  label: Text(
                    category.title,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  onPressed: () {
                    if (!_isSubscribed(context)) {
                      showPaywallBottomSheet(context);
                      return;
                    }
                    context.push(
                      '${AppRoutes.sections}/${category.id}?title=${Uri.encodeComponent(category.title)}',
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _AdviceBanner extends StatelessWidget {
  const _AdviceBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bannerBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.daily_tip,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          ImageSliderWidget(),
          // ClipRRect(
          //     borderRadius: BorderRadius.circular(12),
          //     child: ImageWithShimmer(imageUrl: '', width: double.infinity, height: 150)),
          // Container(
          //   height: 120,
          //   decoration: BoxDecoration(
          //     color: AppColors.card,
          //     borderRadius: BorderRadius.circular(12),
          //   ),
          //   child: const Center(child: Text('Баннер из админки')),
          // ),
        ],
      ),
    );
  }
}

class _PopularArticlesSection extends StatefulWidget {
  const _PopularArticlesSection();

  @override
  State<_PopularArticlesSection> createState() =>
      _PopularArticlesSectionState();
}

class _PopularArticlesSectionState extends State<_PopularArticlesSection> {
  @override
  void initState() {
    super.initState();
    context.read<HomeCubit>().loadNewArticles();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.new_articles,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            if (state.newArticlesStatus == NewArticlesStatus.loading &&
                state.newArticles.isEmpty) {
              return const ShimmerArticleRowPlaceholder(height: 140);
            }
            if (state.newArticlesStatus == NewArticlesStatus.failure &&
                state.newArticles.isEmpty) {
              final l10n = AppLocalizations.of(context)!;
              final text = state.newArticlesErrorType != null
                  ? l10n.errorForType(state.newArticlesErrorType)
                  : l10n.error_load_new_articles;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  text,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              );
            }
            if (state.newArticles.isEmpty) {
              return const SizedBox(height: 0);
            }
            return SizedBox(
              height: 180,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: state.newArticles.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  return SizedBox(
                    width: 100, // reduce width
                    child: _ArticleCard(article: state.newArticles[index]),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({required this.article});

  final ArticleModel article;

  @override
  Widget build(BuildContext context) {
    final id = article.id;
    final title = article.title ?? '';
    final imageUrl = article.image ?? '';

    return InkWell(
      onTap: id != null
          ? () {
              if (!_isSubscribed(context)) {
                showPaywallBottomSheet(context);
                return;
              }
              context.push(
                '${AppRoutes.articles}/$id?title=${Uri.encodeComponent(title)}',
              );
            }
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: ImageWithShimmer(
              imageUrl: imageUrl,
              width: double.infinity,
              height: 90,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: InkWell(
              onTap: id != null
                  ? () {
                      if (!_isSubscribed(context)) {
                        showPaywallBottomSheet(context);
                        return;
                      }
                      context.push(
                        '${AppRoutes.articles}/$id?title=${Uri.encodeComponent(title)}',
                      );
                    }
                  : null,
              child: Container(
                padding: const EdgeInsets.all(8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.accentGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  AppLocalizations.of(context)!.read_article,
                  style: const TextStyle(color: AppColors.textOnPrimary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTilesSection extends StatefulWidget {
  const _QuickTilesSection();

  @override
  State<_QuickTilesSection> createState() => _QuickTilesSectionState();
}

class _QuickTilesSectionState extends State<_QuickTilesSection> {
  @override
  void initState() {
    super.initState();
    context.read<HomeCubit>().loadMainCategories();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            if (state.mainCategoriesStatus == MainCategoriesStatus.loading &&
                state.mainCategories.isEmpty) {
              return const ShimmerMainCategoriesPlaceholder(height: 90);
            }
            if (state.mainCategoriesStatus == MainCategoriesStatus.failure &&
                state.mainCategories.isEmpty) {
              final l10n = AppLocalizations.of(context)!;
              final text = state.mainCategoriesErrorType != null
                  ? l10n.errorForType(state.mainCategoriesErrorType)
                  : l10n.error_load_categories;
              return SizedBox(
                child: Center(
                  child: Text(
                    text,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              );
            }
            if (state.mainCategories.isEmpty) {
              return const SizedBox(height: 90);
            }


            final itemWidth = (constraints.maxWidth - (5 * 7)) / 4;

            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.center,
                children: state.mainCategories.take(4).map((category) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: SizedBox(
                      width: itemWidth,
                      child: _MainCategoryTile(category: category),
                    ),
                  );
                }).toList(),
              ),
            );
          },
        );
      },
    );
  }
}

class _MainCategoryTile extends StatelessWidget {
  const _MainCategoryTile({required this.category});

  final ArticleCategoryModel category;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        if (!_isSubscribed(context)) {
          showPaywallBottomSheet(context);
          return;
        }
        context.push(
          '${AppRoutes.sections}/${category.id}?title=${Uri.encodeComponent(category.title)}',
        );
      },
      child: Container(
        padding: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ImageWithShimmer(
                imageUrl: category.image,
                width: double.infinity,
                height: 60,
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1.0),
              child: Text(
                category.title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// class _QuickTilesSection extends StatefulWidget {
//   const _QuickTilesSection();
//
//   @override
//   State<_QuickTilesSection> createState() => _QuickTilesSectionState();
// }
//
// class _QuickTilesSectionState extends State<_QuickTilesSection> {
//   @override
//   void initState() {
//     super.initState();
//     context.read<HomeCubit>().loadMainCategories();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         return BlocBuilder<HomeCubit, HomeState>(
//           builder: (context, state) {
//             if (state.mainCategoriesStatus == MainCategoriesStatus.loading &&
//                 state.mainCategories.isEmpty) {
//               return const ShimmerMainCategoriesPlaceholder(height: 90);
//             }
//             if (state.mainCategoriesStatus == MainCategoriesStatus.failure &&
//                 state.mainCategories.isEmpty) {
//               final l10n = AppLocalizations.of(context)!;
//               final text = state.mainCategoriesErrorType != null
//                   ? l10n.errorForType(state.mainCategoriesErrorType)
//                   : l10n.error_load_categories;
//               return SizedBox(
//                 //  height: 90,
//                 child: Center(
//                   child: Text(
//                     text,
//                     style: const TextStyle(color: AppColors.textSecondary),
//                   ),
//                 ),
//               );
//             }
//             if (state.mainCategories.isEmpty) {
//               return const SizedBox(height: 90);
//             }
//             return SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               child: ConstrainedBox(
//                 constraints: BoxConstraints(minWidth: constraints.maxWidth),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: state.mainCategories.map((category) {
//                     return Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 6),
//                       child: _MainCategoryTile(category: category),
//                     );
//                   }).toList(),
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
// }
//
// class _MainCategoryTile extends StatelessWidget {
//   const _MainCategoryTile({required this.category});
//
//   final ArticleCategoryModel category;
//
//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       borderRadius: BorderRadius.circular(12),
//       onTap: () {
//         if (!_isSubscribed(context)) {
//           showPaywallBottomSheet(context);
//           return;
//         }
//         context.push(
//           '${AppRoutes.sections}/${category.id}?title=${Uri.encodeComponent(category.title)}',
//         );
//       },
//       child: Container(
//         width: 90,
//         padding: const EdgeInsets.only(bottom: 12),
//         decoration: BoxDecoration(
//           color: AppColors.card,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: AppColors.border),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             ClipRRect(
//               borderRadius: BorderRadius.circular(12),
//               child: ImageWithShimmer(
//                 imageUrl: category.image,
//                 width: double.infinity,
//                 height: 90,
//               ),
//             ),
//             const SizedBox(height: 6),
//             Text(
//               category.title,
//               textAlign: TextAlign.center,
//               style: Theme.of(context).textTheme.bodyMedium,
//               maxLines: 2,
//               overflow: TextOverflow.ellipsis,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

