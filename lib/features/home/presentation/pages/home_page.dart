import 'package:baby_care/core/constants/strings/assets_manager.dart';
import 'package:baby_care/core/ui/app_scaffold.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/search_widget.dart';
import 'package:baby_care/core/ui/widgets/shimmer_image.dart';
import 'package:baby_care/core/ui/widgets/shimmer_skeleton.dart';
import 'package:baby_care/features/articles/data/models/article_details_dto.dart';
import 'package:baby_care/features/articles/data/models/category_dto.dart';
import 'package:baby_care/features/articles/presentation/state/article_category/article_category_cubit.dart';
import 'package:baby_care/features/banner/banner_cubit/banner_cubit.dart';
import 'package:baby_care/features/home/presentation/state/home_cubit.dart';
import 'package:baby_care/features/media/data/models/media_file_model.dart';
import 'package:baby_care/features/media/presentation/pages/audio_player_page.dart'
    show AudioPlayerListArgs;
import 'package:baby_care/features/profile/presentation/state/profile_cubit.dart';
import 'package:baby_care/features/subscriprion/presentation/pages/paywall_page.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:baby_care/l10n/error_message_helper.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import 'home_banner.dart';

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
      child: RefreshIndicator(
        onRefresh: () async {
          final bannerCubit = context.read<BannerCubit>();
          final homeCubit = context.read<HomeCubit>();
          await bannerCubit.loadAll(['first', 'second', 'third']);
          await homeCubit.loadNewArticles();
          await homeCubit.loadMainCategories();
          await homeCubit.loadNewVideos();
          if (!context.mounted) return;
          context.read<ArticleCategoriesCubit>().loadArticleCategories();
          context.read<ProfileCubit>().refresh();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: HomePageSearchWidget(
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
              ),
              SizedBox(height: 50, child: _QuickFiltersSection()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _AdviceBanner(),
              ),
              SizedBox(height: 8),

              _NewArticlesSection(),
              SizedBox(height: 8),
              _MainCategories(),
              // _MiniAdBanner(),
              const SizedBox(height: 8),
              const _NewVideosSection(),
              const SizedBox(height: 16),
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
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: const ShimmerHorizontalStripPlaceholder(height: 50),
          );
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
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemBuilder: (context, index) {
              final category = categories[index];

              return Padding(
                padding: const EdgeInsets.all(2),
                child: ActionChip(
                  backgroundColor: _chipColor(index),
                  padding: EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  label: Text(
                    category.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      // fontWeight: FontWeight.w600,
                      letterSpacing: 1.3,
                    ),
                  ),
                  onPressed: () async {
                    final hasSubscribedAccess =
                        await canAccessSubscribedContent(context);
                    if (!context.mounted) return; // ✅ good

                    if (!hasSubscribedAccess) {
                      showPaywallBottomSheet(context);
                      return;
                    }

                    if (category.hasSubCat) {
                      context.push(
                        '${AppRoutes.sections}/${category.id}?title=${Uri.encodeComponent(category.title)}',
                      );
                    } else {
                      context.push(
                        '/articles?categoryId=${category.id}&title=${Uri.encodeComponent(category.title)}',
                      );
                    }
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }

  Color _chipColor(int index) {
    final colors = [
      AppColors.accentPink,
      AppColors.accentBlue,
      AppColors.accentOrange,
      AppColors.accentGreen,
    ];

    return colors[index % colors.length];
  }
}

class _AdviceBanner extends StatelessWidget {
  const _AdviceBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.bannerBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              AppLocalizations.of(context)!.daily_tip,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 12),
          ImageSliderWidget(),
        ],
      ),
    );
  }
}

class _NewArticlesSection extends StatefulWidget {
  const _NewArticlesSection();

  @override
  State<_NewArticlesSection> createState() => _NewArticlesSectionState();
}

class _NewArticlesSectionState extends State<_NewArticlesSection> {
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            AppLocalizations.of(context)!.new_articles,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 4),
        BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            if (state.newArticlesStatus == NewArticlesStatus.loading &&
                state.newArticles.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: const ShimmerArticleRowPlaceholder(height: 140),
              );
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
              return const SizedBox.shrink();
            }
            return SizedBox(
              height: 205,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),

                scrollDirection: Axis.horizontal,
                itemCount: state.newArticles.length > 3
                    ? 3
                    : state.newArticles.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  return SizedBox(
                    width: 124, // reduce width
                    child: _ArticleCard(
                      article: state.newArticles[index],
                      index: index,
                    ),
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
  const _ArticleCard({required this.article, required this.index});

  final ArticleModel article;
  final int index;

  @override
  Widget build(BuildContext context) {
    final id = article.id;
    final title = article.title ?? '';
    final imageUrl = article.images.isNotEmpty
        ? article.images.first.image
        : '';

    return InkWell(
      onTap: id != null
          ? () async {
              final hasSubscribedAccess = await canAccessSubscribedContent(
                context,
              );
              if (!context.mounted) return;

              if (!hasSubscribedAccess) {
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
        decoration: BoxDecoration(
          color: AppColors.bannerBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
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
            Container(
              height: 45,
              alignment: Alignment.center,

              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: InkWell(
                onTap: id != null
                    ? () async {
                        final hasSubscribedAccess =
                            await canAccessSubscribedContent(context);
                        if (!context.mounted) return;

                        if (!hasSubscribedAccess) {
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
                    color: index % 2 == 0
                        ? AppColors.accentBlue
                        : AppColors.accentPink,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.read_article,
                    style: const TextStyle(
                      color: AppColors.textOnPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MainCategories extends StatefulWidget {
  const _MainCategories();

  @override
  State<_MainCategories> createState() => _MainCategoriesState();
}

class _MainCategoriesState extends State<_MainCategories> {
  @override
  void initState() {
    super.initState();
    context.read<HomeCubit>().loadMainCategories();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 165,
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state.mainCategoriesStatus == MainCategoriesStatus.loading &&
              state.mainCategories.isEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: const ShimmerMainCategoriesPlaceholder(height: 140),
            );
          }

          if (state.mainCategoriesStatus == MainCategoriesStatus.failure &&
              state.mainCategories.isEmpty) {
            final l10n = AppLocalizations.of(context)!;
            final text = state.mainCategoriesErrorType != null
                ? l10n.errorForType(state.mainCategoriesErrorType)
                : l10n.error_load_categories;

            return Center(
              child: Text(
                text,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            );
          }

          if (state.mainCategories.isEmpty) {
            return const SizedBox.shrink();
          }

          final categories = state.mainCategories;

          return ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              return SizedBox(
                width: 124,
                child: _MainCategoryTile(category: categories[index]),
              );
            },
          );
        },
      ),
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
      onTap: () async {
        final hasSubscribedAccess = await canAccessSubscribedContent(context);
        if (!context.mounted) return;

        if (!hasSubscribedAccess) {
          showPaywallBottomSheet(context);
          return;
        }

        if (category.hasSubCat) {
          context.push(
            '/sections/${category.id}?title=${Uri.encodeComponent(category.title)}',
          );
        } else {
          context.push(
            '/articles?categoryId=${category.id}&title=${Uri.encodeComponent(category.title)}',
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.bannerBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ImageWithShimmer(
                imageUrl: category.image,
                width: double.infinity,
                height: 90,
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                category.title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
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

class _NewVideosSection extends StatefulWidget {
  const _NewVideosSection();

  @override
  State<_NewVideosSection> createState() => _NewVideosSectionState();
}

class _NewVideosSectionState extends State<_NewVideosSection> {
  @override
  void initState() {
    super.initState();
    context.read<HomeCubit>().loadNewVideos();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            AppLocalizations.of(context)!.new_videos,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 4),
        BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            if (state.newVideosStatus == NewVideosStatus.loading &&
                state.newVideos.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: ShimmerArticleRowPlaceholder(height: 140),
              );
            }
            if (state.newVideosStatus == NewVideosStatus.failure &&
                state.newVideos.isEmpty) {
              final l10n = AppLocalizations.of(context)!;
              final text = state.newVideosErrorType != null
                  ? l10n.errorForType(state.newVideosErrorType)
                  : l10n.error_load_video;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  text,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              );
            }
            if (state.newVideos.isEmpty) {
              return const SizedBox.shrink();
            }
            final videos = state.newVideos;
            final videoIds = videos.map((e) => e.id).toList();
            return SizedBox(
              height: 180,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: videos.length > 3 ? 3 : videos.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  return SizedBox(
                    width: 220,
                    child: _VideoCard(
                      video: videos[index],
                      listArgs: AudioPlayerListArgs(
                        mediaIds: videoIds,
                        currentIndex: index,
                      ),
                    ),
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

class _VideoCard extends StatelessWidget {
  const _VideoCard({required this.video, required this.listArgs});

  final MediaFileModel video;
  final AudioPlayerListArgs listArgs;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      shadowColor: Colors.black26,
      child: InkWell(
        onTap: () async {
          final hasSubscribedAccess = await canAccessSubscribedContent(context);
          if (!context.mounted) return;

          if (!hasSubscribedAccess) {
            showPaywallBottomSheet(context);
            return;
          }

          context.push(
            '${AppRoutes.media}/play-video/${video.id}',
            extra: listArgs,
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildThumbnail(context),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
              child: Text(
                video.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnail(BuildContext context) {
    final url = video.image;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (url != null && url.isNotEmpty)
            CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              placeholder: (ctx, _) => Shimmer.fromColors(
                baseColor: Theme.of(ctx).cardColor,
                highlightColor: AppColors.success,
                child: Container(color: Colors.white),
              ),
              errorWidget: (_, __, ___) =>
                  Image.asset(ImageAssets.noImage, fit: BoxFit.cover),
            )
          else
            Image.asset(ImageAssets.noImage, fit: BoxFit.cover),
          Center(
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
