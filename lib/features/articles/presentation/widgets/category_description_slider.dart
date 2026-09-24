import 'package:baby_care/core/ui/widgets/banner_slider.dart';
import 'package:baby_care/features/articles/data/models/category_feed.dart';
import 'package:baby_care/features/banner/data/banner_model.dart';
import 'package:flutter/material.dart';

class CategoryDescriptionSlider extends StatelessWidget {
  const CategoryDescriptionSlider({super.key, required this.banners});

  final List<CategoryBannerModel> banners;

  @override
  Widget build(BuildContext context) {
    if (banners.isEmpty) return const SizedBox.shrink();
    final models = banners
        .map(
          (banner) => BannerModel(
            id: banner.id,
            image: banner.image,
            link: banner.link,
          ),
        )
        .toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: CarouselSliderImage(bannerData: models, aspectRatio: 16 / 7),
    );
  }
}
