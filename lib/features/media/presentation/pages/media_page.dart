import 'package:baby_care/core/constants/strings/app_strings.dart';
import 'package:baby_care/core/ui/app_scaffold.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_image.dart';
import 'package:baby_care/features/home/presentation/pages/home_banner.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MediaPage extends StatelessWidget {
  const MediaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: AppLocalizations.of(context)!.media_title,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            MediaSliderWidget(),
            const SizedBox(height: 20),

            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: _MediaTile(
                      icon: Icons.video_collection,
                      onTap: () => context.push('/media/video'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MediaTile(
                      icon: Icons.audiotrack_outlined,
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
  final IconData icon;
  final VoidCallback onTap;

  const _MediaTile({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),

      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: ImageWithShimmer(
              imageUrl: AppStrings.img,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          Center(child: Icon(icon, size: 28, color: AppColors.primary)),
        ],
      ),
    );
  }
}
