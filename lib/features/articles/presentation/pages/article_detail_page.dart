import 'dart:async';

import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/states/language_cubit.dart';
import 'package:baby_care/core/storage/secure_storage.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/banner_slider.dart';
import 'package:baby_care/core/ui/widgets/shimmer_image.dart';
import 'package:baby_care/features/articles/data/models/article_details_dto.dart';
import 'package:baby_care/features/articles/presentation/pages/article_audio_player_page.dart';
import 'package:baby_care/features/articles/presentation/state/article_detail/article_details_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/ui/app_scaffold.dart';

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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.error_message),
            ),
          );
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
          ..._buildMediaSection(context, article),
          const SizedBox(height: 16),

          ArticleStatsRow(
            readCount: article.readCount ?? 0,
            viewCount: article.viewCount ?? 0,
            likeCount: article.likeCount ?? 0,
            isLiked: article.isLiked,
            onLikeTap: () => context.read<ArticleDetailsCubit>().toggleLike(),
          ),

          const SizedBox(height: 12),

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
                  const Icon(Icons.headphones, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.article_listen_audio_hint,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      final locale = context.read<LanguageCubit>().state;
                      String audioUrl = article.fullAudioUrlForLocale(locale);
                      if (audioUrl.isEmpty) {
                        audioUrl = locale.languageCode == 'ru'
                            ? article.fullAudioTmUrl
                            : article.fullAudioRuUrl;
                      }
                      if (audioUrl.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              AppLocalizations.of(context)!.error_load_audio,
                            ),
                          ),
                        );
                        return;
                      }
                      context.push(
                        AppRoutes.articleAudioPlayer,
                        extra: ArticleAudioPlayerArgs(
                          audioUrl: audioUrl,
                          title: title,
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.play_circle_fill,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          if (article.hasAudioTm || article.hasAudioRu)
            const SizedBox(height: 12),

          // Description (with optional "Read more" and read-count API)
          _ArticleDescription(article: article),
        ],
      ),
    );
  }
  static List<Widget> _buildMediaSection(
      BuildContext context,
      ArticleModel article,
      ) {
    if (article.hasVideo) {
      return [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.bannerBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: ArticleVideoPlayer(videoUrl: article.fullVideoUrl),
          ),
        ),
      ];
    }

    final urls = article.displayImageUrls;

    if (urls.isEmpty) {
      return [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.bannerBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Center(
                child: Icon(
                  Icons.image_not_supported_outlined,
                  size: 48,
                  color: AppColors.textHint,
                ),
              ),
            ),
          ),
        ),
      ];
    }

    if (urls.length == 1) {
      return [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.bannerBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ImageWithShimmer(
                imageUrl: urls[0],
                width: double.infinity,
                height: double.infinity,
              ),
            ),
          ),
        ),
      ];
    }

    final sliderUrls = urls.skip(1).toList();

    return [
      BlocProvider(
        create: (_) => CarouselBloc(),
        child: BlocBuilder<CarouselBloc, int>(
          builder: (context, currentIndex) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.bannerBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: CarouselSlider.builder(
                        itemCount: sliderUrls.length,
                        options: CarouselOptions(
                          onPageChanged: (index, reason) {
                            context.read<CarouselBloc>().updateCurrentIndex(index);
                          },
                          aspectRatio: 16 / 9,
                          viewportFraction: 1,
                          initialPage: 0,
                          enableInfiniteScroll: sliderUrls.length > 1,
                          autoPlay: sliderUrls.length > 1,
                          autoPlayInterval: const Duration(seconds: 4),
                          autoPlayAnimationDuration: const Duration(
                            milliseconds: 300,
                          ),
                          enlargeCenterPage: false,
                          scrollDirection: Axis.horizontal,
                        ),
                        itemBuilder: (context, index, realIndex) {
                          return ImageWithShimmer(
                            imageUrl: sliderUrls[index],
                            width: double.infinity,
                            height: double.infinity,
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedSmoothIndicator(
                  activeIndex: currentIndex,
                  count: sliderUrls.length,
                  effect: ExpandingDotsEffect(
                    dotHeight: 8,
                    dotWidth: 8,
                    spacing: 6,
                    dotColor: AppColors.textHint,
                    activeDotColor: AppColors.primary,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ];
  }
  // static List<Widget> _buildMediaSection(
  //   BuildContext context,
  //   ArticleModel article,
  // ) {
  //   if (article.hasVideo) {
  //     return [
  //       AspectRatio(
  //         aspectRatio: 16 / 9,
  //         child: Container(
  //           decoration: BoxDecoration(
  //             color: AppColors.bannerBackground,
  //             borderRadius: BorderRadius.circular(16),
  //             border: Border.all(color: AppColors.border),
  //           ),
  //           child: ArticleVideoPlayer(videoUrl: article.fullVideoUrl),
  //         ),
  //       ),
  //     ];
  //   }
  //   final urls = article.displayImageUrls;
  //   if (urls.isEmpty) {
  //     return [
  //       AspectRatio(
  //         aspectRatio: 16 / 9,
  //         child: Container(
  //           decoration: BoxDecoration(
  //             color: AppColors.bannerBackground,
  //             borderRadius: BorderRadius.circular(16),
  //             border: Border.all(color: AppColors.border),
  //           ),
  //           child: ClipRRect(
  //             borderRadius: BorderRadius.circular(16),
  //             child: Center(
  //               child: Icon(
  //                 Icons.image_not_supported_outlined,
  //                 size: 48,
  //                 color: AppColors.textHint,
  //               ),
  //             ),
  //           ),
  //         ),
  //       ),
  //     ];
  //   }
  //   if (urls.length == 1) {
  //     return [
  //       AspectRatio(
  //         aspectRatio: 16 / 9,
  //         child: Container(
  //           decoration: BoxDecoration(
  //             color: AppColors.bannerBackground,
  //             borderRadius: BorderRadius.circular(16),
  //             border: Border.all(color: AppColors.border),
  //           ),
  //           child: ClipRRect(
  //             borderRadius: BorderRadius.circular(16),
  //             child: ImageWithShimmer(
  //               imageUrl: urls[0],
  //               width: double.infinity,
  //               height: double.infinity,
  //             ),
  //           ),
  //         ),
  //       ),
  //     ];
  //   }
  //   return [
  //     BlocProvider(
  //       create: (_) => CarouselBloc(),
  //       child: BlocBuilder<CarouselBloc, int>(
  //         builder: (context, currentIndex) {
  //           return Column(
  //             mainAxisSize: MainAxisSize.min,
  //             crossAxisAlignment: CrossAxisAlignment.center,
  //             children: [
  //               AspectRatio(
  //                 aspectRatio: 16 / 9,
  //                 child: Container(
  //                   decoration: BoxDecoration(
  //                     color: AppColors.bannerBackground,
  //                     borderRadius: BorderRadius.circular(16),
  //                     border: Border.all(color: AppColors.border),
  //                   ),
  //                   child: ClipRRect(
  //                     borderRadius: BorderRadius.circular(16),
  //                     child: CarouselSlider.builder(
  //                       itemCount: urls.length,
  //                       options: CarouselOptions(
  //                         onPageChanged: (index, reason) {
  //                           context.read<CarouselBloc>().updateCurrentIndex(
  //                             index,
  //                           );
  //                         },
  //                         aspectRatio: 16 / 9,
  //                         viewportFraction: 1,
  //                         initialPage: 0,
  //                         enableInfiniteScroll: true,
  //                         autoPlay: true,
  //                         autoPlayInterval: const Duration(seconds: 4),
  //                         autoPlayAnimationDuration: const Duration(
  //                           milliseconds: 300,
  //                         ),
  //                         enlargeCenterPage: false,
  //                         scrollDirection: Axis.horizontal,
  //                       ),
  //                       itemBuilder: (context, index, realIndex) {
  //                         return ImageWithShimmer(
  //                           imageUrl: urls[index],
  //                           width: double.infinity,
  //                           height: double.infinity,
  //                         );
  //                       },
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //               const SizedBox(height: 8),
  //               AnimatedSmoothIndicator(
  //                 activeIndex: currentIndex,
  //                 count: urls.length,
  //                 effect: ExpandingDotsEffect(
  //                   dotHeight: 8,
  //                   dotWidth: 8,
  //                   spacing: 6,
  //                   dotColor: AppColors.textHint,
  //                   activeDotColor: AppColors.primary,
  //                 ),
  //               ),
  //             ],
  //           );
  //         },
  //       ),
  //     ),
  //   ];
  // }
}

/// Description text: if more than 5 lines, show 5 lines + "Read more" button.
/// On "Read more" tap: expand and POST read API.
class _ArticleDescription extends StatefulWidget {
  final ArticleModel article;

  const _ArticleDescription({required this.article});

  @override
  State<_ArticleDescription> createState() => _ArticleDescriptionState();
}

class _ArticleDescriptionState extends State<_ArticleDescription> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final description = (widget.article.description?.trim().isNotEmpty ?? false)
        ? widget.article.description!.trim()
        : '';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (description.isEmpty) {
            return Text(
              description,
              style: Theme.of(context).textTheme.bodyLarge,
            );
          }

          final style =
              Theme.of(context).textTheme.bodyLarge ?? const TextStyle();
          final span = TextSpan(text: description, style: style);
          final painter = TextPainter(
            text: span,
            maxLines: 5,
            textDirection: TextDirection.ltr,
          );
          painter.layout(maxWidth: constraints.maxWidth);
          final hasMoreThanFiveLines = painter.didExceedMaxLines;
          final showReadMore = !_expanded && hasMoreThanFiveLines;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                description,
                style: style,
                maxLines: showReadMore ? 5 : null,
                overflow: showReadMore ? TextOverflow.ellipsis : null,
              ),
              if (showReadMore)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      setState(() => _expanded = true);
                      context.read<ArticleDetailsCubit>().recordRead();
                    },
                    child: Text(AppLocalizations.of(context)!.read_more),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class ArticleVideoPlayer extends StatefulWidget {
  final String videoUrl;

  const ArticleVideoPlayer({super.key, required this.videoUrl});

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
      final token = await locator<SecureStorage>().getAccessToken();
      final headers = <String, String>{
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final vc = VideoPlayerController.networkUrl(
        Uri.parse(widget.videoUrl),
        httpHeaders: headers,
        formatHint: VideoFormat.other,
      );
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
    } catch (e, st) {
      debugPrint('Video init failed: $e\n$st');
      _timeoutTimer?.cancel();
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
  final bool isLiked;
  final VoidCallback? onLikeTap;

  const ArticleStatsRow({
    super.key,
    required this.readCount,
    required this.viewCount,
    required this.likeCount,
    this.isLiked = false,
    this.onLikeTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget stat(IconData icon, String label, int value) {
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
        stat(Icons.menu_book_rounded, l10n.stat_read, readCount),
        const SizedBox(width: 10),
        stat(Icons.remove_red_eye_rounded, l10n.stat_views, viewCount),
        const SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onTap: onLikeTap,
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
                  Icon(
                    isLiked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 18,
                    color: isLiked ? Colors.red : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$likeCount',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      l10n.stat_likes,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
