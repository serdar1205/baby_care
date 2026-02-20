import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../../core/ui/app_scaffold.dart';

class ArticlePage extends StatelessWidget {
  final String articleId;
  final String title;

  const ArticlePage({
    super.key,
    required this.articleId,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'makala',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Media (image/video)
          AspectRatio(
            aspectRatio: 16 / 9,

            child: Container(
              height: 210,
              decoration: BoxDecoration(
                color: AppColors.bannerBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: const Center(child: Text('makala degişli surat / gysga wideo')),
            ),
          ),
          const SizedBox(height: 16),

          // Title
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 12),

          // Audio listen block (optional)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.play_circle_fill, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'makalany sesi diňlemek (naушnik)',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('Play'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Text
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              'makalanyň teksti\n\n'
                  'Bu ýerde makalanyň doly teksti görkeziler. Häzir bu diňe UI-zaglushka.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
