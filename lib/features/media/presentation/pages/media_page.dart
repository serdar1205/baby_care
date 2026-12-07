import 'package:baby_care/core/constants/strings/assets_manager.dart';
import 'package:baby_care/core/ui/app_scaffold.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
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
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: _MediaTile(
                      title: AppLocalizations.of(context)!.media_video,
                      image: ImageAssets.video,
                      onTap: () => context.push('/media/video'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MediaTile(
                      title: AppLocalizations.of(context)!.media_audio,
                      image: ImageAssets.audio,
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
  final VoidCallback onTap;
  final String image;
  final String title;

  const _MediaTile({
    required this.image,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),

      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(image),
          ),
          Positioned(
            bottom: 0,
            right: 5,
            left: 5,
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
                style: Theme.of(context).textTheme.titleLarge,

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
