import 'package:baby_care/core/ui/app_scaffold.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_image.dart' show ImageWithShimmer, img, img2;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MediaPage extends StatelessWidget {
  const MediaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final flierHeight = height / 2 - 50;
    return  AppScaffold(
      title: 'Media',
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Верхний баннер
            // Container(
            //   height: flierHeight,
            //   width: double.infinity,
            //   decoration: BoxDecoration(
            //     color: AppColors.bannerBackground,
            //     borderRadius: BorderRadius.circular(16),
            //     border: Border.all(color: AppColors.border),
            //   ),
            //   child: const Center(child: Text('flayer 5 sahypa')),
            // ),
            ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: ImageWithShimmer(imageUrl: img2, width: double.infinity, height: flierHeight)),
            const SizedBox(height: 20),

            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: _MediaTile(
                      title: 'video (znaçok video)',
                      onTap: () => context.push('/media/video'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MediaTile(
                      title: 'audio (znaçok audio)',
                      onTap: () => context.push('/media/audio'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaTile extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _MediaTile({
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child:

          ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ImageWithShimmer(imageUrl: img2, width: double.infinity, height: double.infinity)),
          // Container(
          //   decoration: BoxDecoration(
          //     color: AppColors.card,
          //     borderRadius: BorderRadius.circular(16),
          //     border: Border.all(color: AppColors.border),
          //   ),
          //   child: Center(
          //     child: Text(
          //       title,
          //       textAlign: TextAlign.center,
          //     ),
          //   ),
          // ),
        ),
    Center(
      child: Text(
        title,
        textAlign: TextAlign.center,
      ),
    ),
      ],
    );
  }
}
