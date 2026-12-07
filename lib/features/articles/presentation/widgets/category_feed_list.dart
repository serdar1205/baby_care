import 'package:baby_care/features/articles/data/models/category_dto.dart';
import 'package:baby_care/features/articles/data/models/category_feed.dart';
import 'package:baby_care/features/articles/presentation/banner_link.dart';
import 'package:baby_care/features/articles/presentation/widgets/ad_banner_card.dart';
import 'package:baby_care/features/articles/presentation/widgets/articles_view_mode.dart';
import 'package:baby_care/features/articles/presentation/widgets/category_card.dart';
import 'package:flutter/material.dart';

sealed class CategoryFeedRow {
  const CategoryFeedRow();
}

class CategoryFeedPairRow extends CategoryFeedRow {
  const CategoryFeedPairRow(this.first, this.second);

  final ArticleCategoryModel first;
  final ArticleCategoryModel? second;
}

class CategoryFeedBannerRow extends CategoryFeedRow {
  const CategoryFeedBannerRow(this.banner);

  final AdBannerModel banner;
}

List<CategoryFeedRow> buildCategoryFeedRows(List<CategoryFeedItem> items) {
  final rows = <CategoryFeedRow>[];
  ArticleCategoryModel? pending;
  for (final item in items) {
    switch (item) {
      case CategoryFeedBanner(:final banner):
        if (pending != null) {
          rows.add(CategoryFeedPairRow(pending, null));
          pending = null;
        }
        rows.add(CategoryFeedBannerRow(banner));
      case CategoryFeedCategory(:final category):
        if (pending == null) {
          pending = category;
        } else {
          rows.add(CategoryFeedPairRow(pending, category));
          pending = null;
        }
    }
  }
  if (pending != null) {
    rows.add(CategoryFeedPairRow(pending, null));
  }
  return rows;
}

class CategoryFeedSliver extends StatelessWidget {
  const CategoryFeedSliver({
    super.key,
    required this.items,
    required this.onCategoryTap,
    this.locked = false,
    this.padding = const EdgeInsets.all(16),
  });

  final List<CategoryFeedItem> items;
  final ValueChanged<ArticleCategoryModel> onCategoryTap;
  final bool locked;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final rows = buildCategoryFeedRows(items);
    return SliverPadding(
      padding: padding,
      sliver: SliverList.separated(
        itemCount: rows.length,
        separatorBuilder: (_, __) =>
            const SizedBox(height: ArticlesViewLayout.gridSpacing),
        itemBuilder: (context, index) {
          return _CategoryFeedRowView(
            row: rows[index],
            locked: locked,
            onCategoryTap: onCategoryTap,
          );
        },
      ),
    );
  }
}

class _CategoryFeedRowView extends StatelessWidget {
  const _CategoryFeedRowView({
    required this.row,
    required this.onCategoryTap,
    required this.locked,
  });

  final CategoryFeedRow row;
  final ValueChanged<ArticleCategoryModel> onCategoryTap;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return switch (row) {
      CategoryFeedBannerRow(:final banner) => AdBannerCard(
        imageUrl: banner.image,
        onTap: () => BannerLink.open(context, banner),
      ),
      CategoryFeedPairRow(:final first, :final second) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _CategoryTile(
              category: first,
              locked: locked,
              onTap: onCategoryTap,
            ),
          ),
          const SizedBox(width: ArticlesViewLayout.gridSpacing),
          Expanded(
            child: second == null
                ? const SizedBox.shrink()
                : _CategoryTile(
                    category: second,
                    locked: locked,
                    onTap: onCategoryTap,
                  ),
          ),
        ],
      ),
    };
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.onTap,
    required this.locked,
  });

  final ArticleCategoryModel category;
  final ValueChanged<ArticleCategoryModel> onTap;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: ArticlesViewLayout.gridChildAspectRatio,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => onTap(category),
        child: CategoryCard(
          title: category.title,
          image: category.coverImage,
          locked: locked,
        ),
      ),
    );
  }
}
