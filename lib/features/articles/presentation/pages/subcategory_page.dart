import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_image.dart';
import 'package:baby_care/core/ui/widgets/shimmer_skeleton.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:baby_care/l10n/error_message_helper.dart';
import 'package:baby_care/features/articles/presentation/state/article_subcategory/article_sub_category_cubit.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/ui/app_scaffold.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'articles_category_page.dart';

class SubcategoryPage extends StatefulWidget {
  final int sectionId;
  final String title;

  const SubcategoryPage({
    super.key,
    required this.sectionId,
    required this.title,
  });

  @override
  State<SubcategoryPage> createState() => _SubcategoryPageState();
}

class _SubcategoryPageState extends State<SubcategoryPage> {
  @override
  void initState() {
    super.initState();
    locator<ArticleSubCategoryCubit>().loadArticleCategories(widget.sectionId);
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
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
              final l10n = AppLocalizations.of(context)!;
              final text = l10n.errorForType(state.errorType);
              return Center(child: Text(text));
            }

            if (state is ArticleSubCategoriesLoaded) {
              final categories = state.categories;

              if (categories.isEmpty) {
                return Center(
                  child: Text(AppLocalizations.of(context)!.no_data),
                );
              }

              return GridView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: categories.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.05,
                ),
                itemBuilder: (context, index) {
                  final c = categories[index];

                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      context.push(
                        '/articles?categoryId=${c.id}&title=${Uri.encodeComponent(c.title)}',
                      );
                    },
                    child: CategoryCard(title: c.title, image: c.image),
                  );
                },
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.title,
    required this.image,
  });

  final String image;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        // border: Border.all(color: AppColors.border),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ImageWithShimmer(
                imageUrl: image,
                width: double.infinity,
                height: 190,
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.card.withAlpha(150),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
