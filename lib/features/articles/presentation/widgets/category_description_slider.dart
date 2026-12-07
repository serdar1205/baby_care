import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/banner_slider.dart';
import 'package:baby_care/features/articles/data/models/category_feed.dart';
import 'package:baby_care/features/banner/data/banner_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

class CategoryDescriptionSlider extends StatelessWidget {
  const CategoryDescriptionSlider({
    super.key,
    this.banners = const [],
    this.description = '',
  });

  final List<CategoryBannerModel> banners;
  final String description;

  @override
  Widget build(BuildContext context) {
    final text = description.trim();
    if (banners.isEmpty && text.isEmpty) return const SizedBox.shrink();
    final models = banners
        .map(
          (banner) => BannerModel(
            id: banner.id,
            image: banner.image,
            link: banner.link,
          ),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (models.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: CarouselSliderImage(bannerData: models, aspectRatio: 16 / 7),
          ),
        if (text.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: text.contains('<')
                ? Html(
                    data: text,
                    style: {
                      'body': Style(
                        fontSize: FontSize(
                          Theme.of(context).textTheme.bodyLarge?.fontSize ?? 16,
                        ),
                        color: AppColors.textPrimary,
                        margin: Margins.zero,
                        padding: HtmlPaddings.zero,
                      ),
                    },
                  )
                : Text(
                    text,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
          ),
      ],
    );
  }
}
