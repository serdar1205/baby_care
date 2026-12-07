import 'package:baby_care/core/ui/widgets/shimmer_image.dart';
import 'package:flutter/material.dart';

class AdBannerCard extends StatelessWidget {
  const AdBannerCard({super.key, required this.imageUrl, required this.onTap});

  final String imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: 16 / 7,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: ImageWithShimmer(
            imageUrl: imageUrl,
            width: double.infinity,
            height: double.infinity,
          ),
        ),
      ),
    );
  }
}
