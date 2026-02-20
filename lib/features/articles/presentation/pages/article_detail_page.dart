import 'dart:async';
import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_image.dart';
import 'package:baby_care/features/articles/data/models/article_details_dto.dart';
import 'package:baby_care/features/articles/presentation/state/article_detail/article_details_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/ui/app_scaffold.dart';
import 'package:video_player/video_player.dart';

import 'package:chewie/chewie.dart';

class ArticlePage extends StatelessWidget {
  final String articleId;
  final String title;

  const ArticlePage({super.key, required this.articleId, required this.title});

  @override
  Widget build(BuildContext context) {
    final id = int.tryParse(articleId) ?? 0;

    return BlocProvider(
      create: (_) => locator<ArticleDetailsCubit>()..load(id),
      child: _ArticlePageView(fallbackTitle: title),
    );
  }
}

class _ArticlePageView extends StatelessWidget {
  final String fallbackTitle;

  const _ArticlePageView({required this.fallbackTitle});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ArticleDetailsCubit, ArticleDetailsState>(
      listener: (context, state) {
        if (state is ArticleDetailsError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        if (state is ArticleDetailsLoading || state is ArticleDetailsInitial) {
          return AppScaffold(
            title: fallbackTitle,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is ArticleDetailsLoaded) {
          return _Content(article: state.article, fallbackTitle: fallbackTitle);
        }

        // Error / Unauthorized уже обработали listener-ом
        return AppScaffold(title: fallbackTitle, child: SizedBox.shrink());
      },
    );
  }
}

class _Content extends StatelessWidget {
  final ArticleModel article;
  final String fallbackTitle;

  const _Content({required this.article, required this.fallbackTitle});

  @override
  Widget build(BuildContext context) {
    final title = (article.title?.trim().isNotEmpty ?? false)
        ? article.title!.trim()
        : fallbackTitle;

    return AppScaffold(
      title: fallbackTitle,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Media
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.bannerBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: article.hasVideo
                  ? ArticleVideoPlayer(
                videoUrl: article.video!,
              )
                  : ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: ImageWithShimmer(
                  imageUrl: article.image,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            ),
          ),
          // AspectRatio(
          //   aspectRatio: 16 / 9,
          //   child: Container(
          //     decoration: BoxDecoration(
          //       color: AppColors.bannerBackground,
          //       borderRadius: BorderRadius.circular(16),
          //       border: Border.all(color: AppColors.border),
          //     ),
          //     child: article.hasVideo
          //         ? Center(child: Text('video'))
          //         : ClipRRect(
          //       borderRadius: BorderRadius.circular(16),
          //
          //       child: ImageWithShimmer(
          //               imageUrl: article.image,
          //               width: double.infinity,
          //               height: double.infinity,
          //             ),
          //         ),
          //   ),
          // ),
          const SizedBox(height: 16),

          // Title
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
// после Title container
          const SizedBox(height: 12),

          ArticleStatsRow(
            readCount: article.readCount ?? 0,
            viewCount: article.viewCount ?? 0,
            likeCount: article.likeCount ?? 0,
          ),

          const SizedBox(height: 12),
          // Audio block (optional)
          if (article.hasAudioTm || article.hasAudioRu)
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
                    onPressed: () {
                      // TODO: play audio link based on locale
                    },
                    child: const Text('Play'),
                  ),
                ],
              ),
            ),
          if (article.hasAudioTm || article.hasAudioRu)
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
              (article.description?.trim().isNotEmpty ?? false)
                  ? article.description!.trim()
                  : '',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}


class ArticleVideoPlayer extends StatefulWidget {
  final String videoUrl;

  const ArticleVideoPlayer({
    super.key,
    required this.videoUrl,
  });

  @override
  State<ArticleVideoPlayer> createState() => _ArticleVideoPlayerState();
}

class _ArticleVideoPlayerState extends State<ArticleVideoPlayer> {
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;

  Timer? _timeoutTimer;

  bool _isLoading = true;
  bool _showError = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    // reset UI
    _timeoutTimer?.cancel();
    if (mounted) {
      setState(() {
        _isLoading = true;
        _showError = false;
      });
    }

    // 20s timeout
    _timeoutTimer = Timer(const Duration(seconds: 20), () {
      if (!mounted) return;
      if (_chewieController == null) {
        setState(() {
          _isLoading = false;
          _showError = true;
        });
      }
    });

    try {
      final vc = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      await vc.initialize();

      if (!mounted) {
        vc.dispose();
        return;
      }

      final cc = ChewieController(
        videoPlayerController: vc,
        autoPlay: false,
        looping: false,
        allowFullScreen: true,
        allowMuting: true,
      );

      // dispose old controllers (if any)
      _chewieController?.dispose();
      _videoController?.dispose();

      _videoController = vc;
      _chewieController = cc;

      _timeoutTimer?.cancel();

      if (mounted) {
        setState(() {
          _isLoading = false;
          _showError = false;
        });
      }
    } catch (_) {
      _timeoutTimer?.cancel();
      // clean up on failure
      _chewieController?.dispose();
      _videoController?.dispose();
      _chewieController = null;
      _videoController = null;

      if (mounted) {
        setState(() {
          _isLoading = false;
          _showError = true;
        });
      }
    }
  }

  Future<void> _retry() async {
    _timeoutTimer?.cancel();

    _chewieController?.dispose();
    _videoController?.dispose();
    _chewieController = null;
    _videoController = null;

    if (mounted) {
      setState(() {
        _isLoading = true;
        _showError = false;
      });
    }

    await _init();
  }

  @override
  void dispose() {
    _timeoutTimer?.cancel();
    _chewieController?.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // player when ready
          if (_chewieController != null) Chewie(controller: _chewieController!),

          // loading
          if (_isLoading && !_showError)
            const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),

          // error overlay + retry
          if (_showError)
            GestureDetector(
              onTap: _retry,
              behavior: HitTestBehavior.opaque,
              child: Container(
                color: Colors.black45,
                child: const Center(
                  child: Icon(
                    Icons.error_outline,
                    size: 44,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}



class ArticleStatsRow extends StatelessWidget {
  final int readCount;
  final int viewCount;
  final int likeCount;

  const ArticleStatsRow({
    super.key,
    required this.readCount,
    required this.viewCount,
    required this.likeCount,
  });

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String label, int value) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Text(
                '$value',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        item(Icons.menu_book_rounded, 'Read', readCount),
        const SizedBox(width: 10),
        item(Icons.remove_red_eye_rounded, 'Views', viewCount),
        const SizedBox(width: 10),
        item(Icons.favorite_rounded, 'Likes', likeCount),
      ],
    );
  }
}
// class ArticlePage extends StatelessWidget {
//   final String articleId;
//   final String title;
//
//   const ArticlePage({
//     super.key,
//     required this.articleId,
//     required this.title,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return AppScaffold(
//       title: 'makala',
//       child: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           // Media (image/video)
//           AspectRatio(
//             aspectRatio: 16 / 9,
//
//             child: Container(
//               height: 210,
//               decoration: BoxDecoration(
//                 color: AppColors.bannerBackground,
//                 borderRadius: BorderRadius.circular(16),
//                 border: Border.all(color: AppColors.border),
//               ),
//               child: const Center(child: Text('makala degişli surat / gysga wideo')),
//             ),
//           ),
//           const SizedBox(height: 16),
//
//           // Title
//           Container(
//             padding: const EdgeInsets.all(14),
//             decoration: BoxDecoration(
//               color: AppColors.card,
//               borderRadius: BorderRadius.circular(16),
//               border: Border.all(color: AppColors.border),
//             ),
//             child: Text(
//               title,
//               style: Theme.of(context).textTheme.titleLarge,
//             ),
//           ),
//           const SizedBox(height: 12),
//
//           // Audio listen block (optional)
//           Container(
//             padding: const EdgeInsets.all(14),
//             decoration: BoxDecoration(
//               color: AppColors.card,
//               borderRadius: BorderRadius.circular(16),
//               border: Border.all(color: AppColors.border),
//             ),
//             child: Row(
//               children: [
//                 const Icon(Icons.play_circle_fill, color: AppColors.primary),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: Text(
//                     'makalany sesi diňlemek (naушnik)',
//                     style: Theme.of(context).textTheme.bodyMedium,
//                   ),
//                 ),
//                 TextButton(
//                   onPressed: () {},
//                   child: const Text('Play'),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 12),
//
//           // Text
//           Container(
//             padding: const EdgeInsets.all(14),
//             decoration: BoxDecoration(
//               color: AppColors.card,
//               borderRadius: BorderRadius.circular(16),
//               border: Border.all(color: AppColors.border),
//             ),
//             child: Text(
//               'makalanyň teksti\n\n'
//                   'Bu ýerde makalanyň doly teksti görkeziler. Häzir bu diňe UI-zaglushka.',
//               style: Theme.of(context).textTheme.bodyMedium,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
