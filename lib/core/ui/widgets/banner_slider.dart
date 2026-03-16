import 'package:baby_care/core/constants/strings/app_strings.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/slider_image.dart';
import 'package:baby_care/core/utils/open_url.dart';
import 'package:baby_care/features/banner/data/banner_model.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class CarouselBloc extends Cubit<int> {
  CarouselBloc() : super(0);

  void updateCurrentIndex(int index) => emit(index);
}

class CarouselSliderImage extends StatelessWidget {
  final List<BannerModel> bannerData;
  final double aspectRatio;

  const CarouselSliderImage({
    super.key,
    required this.bannerData,
    required this.aspectRatio,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CarouselBloc(),
      child: BlocBuilder<CarouselBloc, int>(
        builder: (context, currentIndexOfSlider) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.bannerBackground,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CarouselSlider.builder(
                    itemCount: bannerData.length,
                    options: CarouselOptions(
                      onPageChanged: (index, reason) {
                        context.read<CarouselBloc>().updateCurrentIndex(index);
                      },
                      aspectRatio: aspectRatio,
                      viewportFraction: 1,
                      initialPage: 0,
                      enableInfiniteScroll: true,
                      reverse: false,
                      autoPlay: true,
                      autoPlayInterval: const Duration(seconds: 4),
                      autoPlayAnimationDuration: const Duration(
                        milliseconds: 300,
                      ),
                      autoPlayCurve: Curves.linear,
                      enlargeCenterPage: false,
                      scrollDirection: Axis.horizontal,
                    ),
                    itemBuilder:
                        (
                          BuildContext context,
                          int itemIndex,
                          int pageViewIndex,
                        ) {
                          return InkWell(
                            onTap: () {
                              final link = bannerData[itemIndex].link;
                              print(link);
                              if (link != null) {
                                openAttachmentUrl(link);
                              }
                            },
                            child: SliderImage(
                              image:
                                  bannerData[itemIndex].image ?? AppStrings.img,
                              bookTitle: '',
                              description: '',
                            ),
                          );
                        },
                  ),
                ),
              ),
              if (bannerData.length > 1) ...[
                const SizedBox(height: 8),
                AnimatedSmoothIndicator(
                  activeIndex: currentIndexOfSlider,
                  count: bannerData.length,
                  effect: ExpandingDotsEffect(
                    dotHeight: 8,
                    dotWidth: 8,
                    spacing: 6,
                    dotColor: AppColors.textHint,
                    activeDotColor: AppColors.primary,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  // goDetails(BannerEntity banner, BuildContext context) {
  //   switch (banner.type) {
  //     case "books":
  //       {
  //         if (banner.slug.isNotEmpty) {
  //           context.push('${AppRoutes.bookDetail}/${banner.slug}');
  //         }
  //       }
  //       break;
  //     case "others":
  //       {
  //         if (banner.link.isNotEmpty) {
  //           final Uri url = Uri.parse(banner.link);
  //
  //           launchUrlLink(url);
  //         }
  //       }
  //       break;
  //     case "genres":
  //       {
  //         if (banner.slug.isNotEmpty) {
  //           context.push('${AppRoutes.selectedCategory}/${banner.slug}');
  //         }
  //       }
  //       break;
  //     case "authors":
  //       {
  //         if (banner.slug.isNotEmpty) {
  //           context.push('${AppRoutes.authorDetail}/${banner.slug}');
  //         }
  //       }
  //       break;
  //   }
  // }
}
