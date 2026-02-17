import 'package:baby_care/core/constants/strings/assets_manager.dart';
import 'package:baby_care/core/constants/strings/endpoints.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

const String img = 'https://cdn.pixabay.com/photo/2023/09/09/09/03/cheetah-8242729_1280.png';
const String img2 = 'https://pashabelman.com/wp-content/uploads/2024/08/Sunrise-Family-Beach-Photography-in-Myrtle-Beach-21.jpg';
class ImageWithShimmer extends StatelessWidget {
  const ImageWithShimmer({
    super.key,
    required this.imageUrl,
    required this.width,
    required this.height,
  });

  final String imageUrl;
  final double height;
  final double width;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl.isNotEmpty ? imageUrl : img2,//'${ApiEndpoints.baseUrl}/$imageUrl',
      height: height,
      width: width,
      fit: BoxFit.cover,
      placeholder: (_, __) => Shimmer.fromColors(
        baseColor: Theme.of(context).cardColor,
        highlightColor: AppColors.success,
        child: SizedBox(
          height: height,
          width: width,
          child: Image.asset(
            ImageAssets.noImage,
            fit: BoxFit.cover,
          ),
        ),
      ),
      errorWidget: (_, __, ___) => SizedBox(
        height: height,
        width: width,
        child: Image.asset(
          ImageAssets.noImage,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}