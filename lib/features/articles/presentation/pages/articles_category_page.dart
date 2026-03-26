import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_skeleton.dart';
import 'package:baby_care/features/articles/data/models/category_dto.dart';
import 'package:baby_care/features/articles/presentation/pages/subcategory_page.dart'
    show CategoryCard;
import 'package:baby_care/features/articles/presentation/state/article_category/article_category_cubit.dart';
import 'package:baby_care/features/home/presentation/state/home_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:baby_care/l10n/error_message_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/ui/app_scaffold.dart';

class ArticlesCategoryPage extends StatefulWidget {
  const ArticlesCategoryPage({super.key});

  @override
  State<ArticlesCategoryPage> createState() => _ArticlesCategoryPageState();
}

class _ArticlesCategoryPageState extends State<ArticlesCategoryPage> {
  static const double _gridPadding = 16;
  static const double _gridCrossSpacing = 12;
  static const double _childAspectRatio = 1.05;
  static const SliverGridDelegateWithFixedCrossAxisCount _categoryGridDelegate =
      SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: _gridCrossSpacing,
        crossAxisSpacing: _gridCrossSpacing,
        childAspectRatio: _childAspectRatio,
      );

  @override
  void initState() {
    super.initState();
    context.read<ArticleCategoriesCubit>().loadArticleCategories();
    final homeState = context.read<HomeCubit>().state;
    if (homeState.mainCategories.isEmpty &&
        homeState.mainCategoriesStatus != MainCategoriesStatus.loading) {
      context.read<HomeCubit>().loadMainCategories();
    }
  }

  void _openCategory(BuildContext context, ArticleCategoryModel item) {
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
                childAspectRatio: _childAspectRatio,
              );
            }

            if (state is ArticleCategoriesError) {
              final l10n = AppLocalizations.of(context)!;
              final text = l10n.errorForType(state.errorType);
              return Center(child: Text(text));
            }

            if (state is ArticleCategoriesLoaded) {
              final items = state.categories;

              return CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.all(_gridPadding),
                    sliver: SliverGrid(
                      gridDelegate: _categoryGridDelegate,
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final item = items[index];
                        return InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _openCategory(context, item),
                          child: CategoryCard(
                            title: item.title,
                            image: item.image,
                          ),
                        );
                      }, childCount: items.length),
                    ),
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
    return SliverToBoxAdapter(
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, homeState) {
          if (homeState.mainCategoriesStatus == MainCategoriesStatus.loading &&
              homeState.mainCategories.isEmpty) {
            return const ShimmerGridPlaceholder(
              itemCount: 4,
              padding: EdgeInsets.fromLTRB(
                _gridPadding,
                _gridPadding,
                _gridPadding,
                0,
              ),
              spacing: _gridCrossSpacing,
              childAspectRatio: _childAspectRatio,
              shrinkWrap: true,
            );
          }

          if (homeState.mainCategoriesStatus == MainCategoriesStatus.failure &&
              homeState.mainCategories.isEmpty) {
            final l10n = AppLocalizations.of(context)!;
            final text = homeState.mainCategoriesErrorType != null
                ? l10n.errorForType(homeState.mainCategoriesErrorType)
                : l10n.error_load_categories;

            return Padding(
              padding: const EdgeInsets.all(_gridPadding),
              child: Center(
                child: Text(
                  text,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
            );
          }

          if (homeState.mainCategories.isEmpty) {
            return const SizedBox.shrink();
          }

          final categories = homeState.mainCategories;

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              _gridPadding,
              0,
              _gridPadding,
              _gridPadding,
            ),
            gridDelegate: _categoryGridDelegate,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _openCategory(context, category),
                child: CategoryCard(
                  title: category.title,
                  image: category.image,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
