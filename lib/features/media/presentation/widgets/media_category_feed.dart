import 'package:baby_care/features/articles/data/models/category_feed.dart';
import 'package:baby_care/features/articles/presentation/banner_link.dart';
import 'package:baby_care/features/articles/presentation/widgets/ad_banner_card.dart';
import 'package:baby_care/features/articles/presentation/widgets/category_card.dart';
import 'package:baby_care/features/media/data/models/media_category_model.dart';
import 'package:flutter/material.dart';

abstract final class MediaCategoryLayout {
  static const double padding = 16;
  static const double spacing = 12;
  static const double childAspectRatio = 1;
}

sealed class MediaCategoryFeedRow {
  const MediaCategoryFeedRow();
}

class MediaCategoryPairRow extends MediaCategoryFeedRow {
  const MediaCategoryPairRow(this.first, this.second);

  final MediaCategoryModel first;
  final MediaCategoryModel? second;
}

class MediaCategoryBannerRow extends MediaCategoryFeedRow {
  const MediaCategoryBannerRow(this.banner);

  final AdBannerModel banner;
}

/// Places a full-width banner under every [adBannerCategoryInterval] categories.
/// Banners cycle in the given order, so a pool of three repeats after the third.
List<MediaCategoryFeedRow> buildMediaCategoryFeedRows(
  List<MediaCategoryModel> categories,
  List<AdBannerModel> banners,
) {
  final rows = <MediaCategoryFeedRow>[];
  var bannerSlot = 0;
  for (var index = 0; index < categories.length; index += 2) {
    final second = index + 1 < categories.length ? categories[index + 1] : null;
    rows.add(MediaCategoryPairRow(categories[index], second));
    final completedCategories = index + 2;
    final groupFilled =
        second != null && completedCategories % adBannerCategoryInterval == 0;
    if (banners.isNotEmpty && groupFilled) {
      rows.add(MediaCategoryBannerRow(banners[bannerSlot % banners.length]));
      bannerSlot++;
    }
  }
  return rows;
}

class MediaCategoryFeed extends StatelessWidget {
  const MediaCategoryFeed({
    super.key,
    required this.categories,
    required this.banners,
    required this.onCategoryTap,
  });

  final List<MediaCategoryModel> categories;
  final List<AdBannerModel> banners;
  final ValueChanged<MediaCategoryModel> onCategoryTap;

  @override
  Widget build(BuildContext context) {
    final rows = buildMediaCategoryFeedRows(categories, banners);
    return ListView.separated(
      padding: const EdgeInsets.all(MediaCategoryLayout.padding),
      itemCount: rows.length,
      separatorBuilder: (_, __) =>
          const SizedBox(height: MediaCategoryLayout.spacing),
      itemBuilder: (context, index) {
        return switch (rows[index]) {
          MediaCategoryBannerRow(:final banner) => AdBannerCard(
            imageUrl: banner.image,
            onTap: () => BannerLink.open(context, banner),
          ),
          MediaCategoryPairRow(:final first, :final second) => Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _MediaCategoryTile(
                  category: first,
                  onTap: onCategoryTap,
                ),
              ),
              const SizedBox(width: MediaCategoryLayout.spacing),
              Expanded(
                child: second == null
                    ? const SizedBox.shrink()
                    : _MediaCategoryTile(
                        category: second,
                        onTap: onCategoryTap,
                      ),
              ),
            ],
          ),
        };
      },
    );
  }
}

class _MediaCategoryTile extends StatelessWidget {
  const _MediaCategoryTile({required this.category, required this.onTap});

  final MediaCategoryModel category;
  final ValueChanged<MediaCategoryModel> onTap;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: MediaCategoryLayout.childAspectRatio,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => onTap(category),
        child: CategoryCard(title: category.title, image: category.cover),
      ),
    );
  }
}
