import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/network/content_access.dart';
import 'package:baby_care/core/ui/app_scaffold.dart';
import 'package:baby_care/core/ui/widgets/shimmer_skeleton.dart';
import 'package:baby_care/features/articles/data/models/category_feed.dart';
import 'package:baby_care/features/articles/presentation/state/article_category/article_category_cubit.dart';
import 'package:baby_care/features/articles/presentation/state/article_subcategory/article_sub_category_cubit.dart';
import 'package:baby_care/features/articles/presentation/widgets/articles_view_mode.dart';
import 'package:baby_care/features/articles/presentation/widgets/category_description_slider.dart';
import 'package:baby_care/features/articles/presentation/widgets/category_feed_list.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:baby_care/l10n/error_message_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SubcategoryPage extends StatefulWidget {
  const SubcategoryPage({
    super.key,
    required this.sectionId,
    required this.title,
  });

  final int sectionId;
  final String title;

  @override
  State<SubcategoryPage> createState() => _SubcategoryPageState();
}

class _SubcategoryPageState extends State<SubcategoryPage> {
  @override
  void initState() {
    super.initState();
    locator<ArticleSubCategoryCubit>().loadArticleCategories(widget.sectionId);
    context.read<ArticleCategoriesCubit>().loadArticleCategoriesIfNeeded();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ArticleSubCategoryCubit, ArticleSubCategoryState>(
      listener: (context, state) {
        if (state is ArticleSubCategoriesError &&
            isContentAccessError(state.errorType)) {
          if (context.canPop()) context.pop();
        }
      },
      child: RefreshIndicator(
        onRefresh: () async {
          locator<ArticleSubCategoryCubit>().loadArticleCategories(
            widget.sectionId,
          );
        },
        child: AppScaffold(
          title: widget.title,
          child: BlocBuilder<ArticleSubCategoryCubit, ArticleSubCategoryState>(
            builder: (context, state) {
              if (state is ArticleSubCategoriesLoading) {
                return const ShimmerGridTallPlaceholder(childAspectRatio: 1.15);
              }

              if (state is ArticleSubCategoriesError) {
                if (isContentAccessError(state.errorType)) {
                  return const SizedBox.shrink();
                }
                final l10n = AppLocalizations.of(context)!;
                return Center(child: Text(l10n.errorForType(state.errorType)));
              }

              if (state is ArticleSubCategoriesLoaded) {
                if (state.items.isEmpty &&
                    state.banners.isEmpty &&
                    state.description.isEmpty) {
                  return Center(
                    child: Text(AppLocalizations.of(context)!.no_data),
                  );
                }

                return BlocBuilder<
                  ArticleCategoriesCubit,
                  ArticleCategoriesState
                >(
                  builder: (context, categoryState) {
                    final pool = categoryState is ArticleCategoriesLoaded
                        ? uniqueAdBanners(categoryState.items)
                        : const <AdBannerModel>[];
                    final items = insertCyclingAdBanners(state.items, pool);

                    return CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        if (state.banners.isNotEmpty ||
                            state.description.isNotEmpty)
                          SliverToBoxAdapter(
                            child: CategoryDescriptionSlider(
                              banners: state.banners,
                              description: state.description,
                            ),
                          ),
                        CategoryFeedSliver(
                          items: items,
                          onCategoryTap: (category) {
                            context.push(
                              '/articles?categoryId=${category.id}&title=${Uri.encodeComponent(category.title)}',
                            );
                          },
                          padding: const EdgeInsets.all(
                            ArticlesViewLayout.gridPadding,
                          ),
                        ),
                      ],
                    );
                  },
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}
