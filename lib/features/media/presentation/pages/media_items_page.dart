import 'dart:async';

import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/constants/strings/assets_manager.dart';
import 'package:baby_care/core/storage/secure_storage.dart';
import 'package:baby_care/core/ui/app_scaffold.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_image.dart';
import 'package:baby_care/core/ui/widgets/shimmer_skeleton.dart';
import 'package:baby_care/features/media/data/media_repository.dart';
import 'package:baby_care/features/media/data/models/media_file_model.dart';
import 'package:baby_care/features/media/presentation/pages/audio_player_page.dart';
import 'package:baby_care/features/media/presentation/state/media_files_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Minimum visible fraction of the tile before resuming playback after scroll.
const double _kVideoTileMinVisibleFraction = 0.2;

class MediaItemsPage extends StatefulWidget {
  const MediaItemsPage({
    super.key,
    required this.categoryId,
    required this.title,
  });

  final int categoryId;
  final String title;

  @override
  State<MediaItemsPage> createState() => _MediaItemsPageState();
}

class _MediaItemsPageState extends State<MediaItemsPage> {
  final ScrollController _scrollController = ScrollController();

  /// Which list row ([MediaFileModel.id]) owns the inline player — not the
  /// playing file id when using next/previous within the playlist.
  final ValueNotifier<int?> _activeTileItemId = ValueNotifier<int?>(null);

  @override
  void initState() {
    super.initState();
    context.read<MediaFilesCubit>().load(widget.categoryId);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _activeTileItemId.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final cubit = context.read<MediaFilesCubit>();
    final state = cubit.state;
    if (!state.hasMore || state.isLoadingMore) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      cubit.load(widget.categoryId, page: (state.meta!.currentPage) + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: widget.title,
      child: SafeArea(
        child: BlocBuilder<MediaFilesCubit, MediaFilesState>(
          builder: (context, state) {
            if (state.status == MediaFilesStatus.loading &&
                state.items.isEmpty) {
              return const ShimmerArticleListPlaceholder(
                itemCount: 6,
                itemHeight: 80,
              );
            }
            if (state.status == MediaFilesStatus.failure &&
                state.items.isEmpty) {
              final l10n = AppLocalizations.of(context)!;
              final text =
                  (state.errorMessage == null || state.errorMessage == 'Error')
                  ? l10n.error_load_media_files
                  : l10n.error_message;
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(text, textAlign: TextAlign.center),
                ),
              );
            }
            if (state.items.isEmpty) {
              return Center(
                child: Text(AppLocalizations.of(context)!.media_no_media_files),
              );
            }
            final itemCount =
                state.items.length + (state.isLoadingMore ? 1 : 0);
            final audioItems = state.items
                .where((e) => e.category?.type == 'audio')
                .toList();
            final audioIds = audioItems.map((e) => e.id).toList();
            final videoItems = state.items
                .where((e) => e.category?.type != 'audio')
                .toList();
            final videoIds = videoItems.map((e) => e.id).toList();

            return ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: itemCount,
              itemBuilder: (context, index) {
                if (index < state.items.length) {
                  final item = state.items[index];
                  final audioIndex = item.category?.type == 'audio'
                      ? audioItems.indexWhere((e) => e.id == item.id)
                      : -1;
                  final videoIndex = item.category?.type != 'audio'
                      ? videoItems.indexWhere((e) => e.id == item.id)
                      : -1;
                  final isAudio = item.category?.type == 'audio';
                  final audioArgs = audioIds.isEmpty
                      ? null
                      : AudioPlayerListArgs(
                          mediaIds: audioIds,
                          currentIndex: audioIndex >= 0 ? audioIndex : 0,
                        );
                  final videoArgs = videoIds.isEmpty
                      ? null
                      : AudioPlayerListArgs(
                          mediaIds: videoIds,
                          currentIndex: videoIndex >= 0 ? videoIndex : 0,
                        );

                  if (isAudio) {
                    return _MediaItemTile(
                      item: item,
                      audioListArgs: audioArgs,
                      videoListArgs: videoArgs,
                    );
                  }
                  return _VideoItemTile(
                    item: item,
                    listArgs: videoArgs,
                    activeTileItemId: _activeTileItemId,
                  );
                }
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _MediaItemTile extends StatelessWidget {
  const _MediaItemTile({
    required this.item,
    this.audioListArgs,
    this.videoListArgs,
  });

  final MediaFileModel item;
  final AudioPlayerListArgs? audioListArgs;
  final AudioPlayerListArgs? videoListArgs;

  @override
  Widget build(BuildContext context) {
    final isAudio = item.category?.type == 'audio';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () {
            if (isAudio) {
              context.push(
                '${AppRoutes.media}/play-audio/${item.id}',
                extra: audioListArgs,
              );
            } else {
              context.push(
                '${AppRoutes.media}/play-video/${item.id}',
                extra: videoListArgs,
              );
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: ImageWithShimmer(
                    imageUrl: item.image,
                    width: 56,
                    height: 56,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VideoItemTile extends StatefulWidget {
  const _VideoItemTile({
    required this.item,
    this.listArgs,
    required this.activeTileItemId,
  });

  final MediaFileModel item;
  final AudioPlayerListArgs? listArgs;
  final ValueNotifier<int?> activeTileItemId;

  @override
  State<_VideoItemTile> createState() => _VideoItemTileState();
}

class _VideoItemTileState extends State<_VideoItemTile> {
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;

  late int _currentIndex;
  MediaFileModel? _displayMedia;
  bool _disposed = false;
  bool _isLoadingVideo = false;
  bool _isChangingSource = false;
  bool _isLocked = false;
  bool _pausedByVisibility = false;
  String? _errorMessage;

  List<int>? get _mediaIds => widget.listArgs?.mediaIds;

  int get _currentMediaId {
    final ids = _mediaIds;
    if (ids != null && _currentIndex >= 0 && _currentIndex < ids.length) {
      return ids[_currentIndex];
    }
    return widget.item.id;
  }

  bool get _hasList => _mediaIds != null && _mediaIds!.isNotEmpty;
  bool get _hasPrevious => _hasList && _currentIndex > 0;
  bool get _hasNext => _hasList && _currentIndex < _mediaIds!.length - 1;
  bool _wasFullScreen = false;
  OverlayEntry? _fullScreenOverlay;
  bool get _isFullScreen => _fullScreenOverlay != null;
  @override
  void initState() {
    super.initState();
    _currentIndex = _resolveInitialIndex();
    widget.activeTileItemId.addListener(_onActiveTileChanged);
  }

  void _disposePlayer({bool clearActiveTile = true}) {
    _chewieController?.dispose();
    _videoController?.dispose();
    _chewieController = null;
    _videoController = null;
    _pausedByVisibility = false;
    _isLoadingVideo = false;
    _isChangingSource = false;
    _isLocked = false;
    _errorMessage = null;
    _displayMedia = null;
    _currentIndex = _resolveInitialIndex();
    if (clearActiveTile && widget.activeTileItemId.value == widget.item.id) {
      widget.activeTileItemId.value = null;
    }
    if (mounted && !_disposed) setState(() {});
  }

  @override
  void dispose() {
    _disposed = true;
    _fullScreenOverlay?.remove();
    _fullScreenOverlay = null;
    widget.activeTileItemId.removeListener(_onActiveTileChanged);
    if (widget.activeTileItemId.value == widget.item.id) {
      widget.activeTileItemId.value = null;
    }
    _chewieController?.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _initVideo(String videoUrl) async {
    try {
      final token = await locator<SecureStorage>().getAccessToken();
      if (!mounted || widget.activeTileItemId.value != widget.item.id) return;

      final headers = <String, String>{
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final vc = VideoPlayerController.networkUrl(
        Uri.parse(videoUrl),
        httpHeaders: headers,
      );

      await vc.initialize();

      if (!mounted) { vc.dispose(); return; }
      if (widget.activeTileItemId.value != widget.item.id) { vc.dispose(); return; }

      vc.addListener(() {
        if (vc.value.isInitialized &&
            !vc.value.isPlaying &&
            !vc.value.isBuffering &&
            vc.value.duration > Duration.zero &&
            vc.value.position >= vc.value.duration) {
          vc.seekTo(Duration.zero);
        }
      });

      final cc = ChewieController(
        videoPlayerController: vc,
        autoPlay: true,
        looping: false,
        allowFullScreen: false, // Chewie fullscreen disabled — we use OverlayEntry
        allowMuting: true,
        showControlsOnInitialize: true,
        errorBuilder: (context, errorMessage) => Center(
          child: Text(errorMessage, style: const TextStyle(color: Colors.white)),
        ),
      );

      final oldCc = _chewieController;
      final oldVc = _videoController;

      _videoController = vc;
      _chewieController = cc;

      if (mounted) {
        setState(() {});
        // Rebuild overlay with new controller if fullscreen is active
        _fullScreenOverlay?.markNeedsBuild();
        // Dispose old controllers after the frame renders the new ones
        WidgetsBinding.instance.addPostFrameCallback((_) {
          oldCc?.dispose();
          oldVc?.dispose();
        });
      } else {
        oldCc?.dispose();
        oldVc?.dispose();
        vc.dispose();
        cc.dispose();
      }
    } catch (e, st) {
      debugPrint('Inline video init failed id=$_currentMediaId error=$e $st');
      _chewieController?.dispose();
      _videoController?.dispose();
      _chewieController = null;
      _videoController = null;
      if (widget.activeTileItemId.value == widget.item.id) {
        widget.activeTileItemId.value = null;
      }
      if (mounted) {
        setState(() {
          _isLoadingVideo = false;
          _isChangingSource = false;
          _errorMessage = 'Failed to load video';
        });
      }
    }
  }

  Future<void> _goToPrevious() async {
    if (!_hasPrevious || _isChangingSource) return;
    setState(() { _currentIndex--; _isLocked = false; });
    await _fetchAndPlay();
    // Overlay stays open — it rebuilds automatically via setState
    _fullScreenOverlay?.markNeedsBuild();
  }

  Future<void> _goToNext() async {
    if (!_hasNext || _isChangingSource) return;
    setState(() { _currentIndex++; _isLocked = false; });
    await _fetchAndPlay();
    _fullScreenOverlay?.markNeedsBuild();
  }

  void _enterFullScreen() {
    if (_chewieController == null || _isFullScreen) return;

    final overlay = Overlay.of(context, rootOverlay: true);

    _fullScreenOverlay = OverlayEntry(
      builder: (_) => Material(
        color: Colors.black,
        child: SafeArea(
          top: false,
          bottom: false,
          child: OrientationBuilder(
            builder: (context, orientation) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  Chewie(controller: _chewieController!),
                  ..._playerChromeOverlayWidgets(safeArea: true),
                ],
              );
            },
          ),
        ),
      ),
    );

    overlay.insert(_fullScreenOverlay!);

    // Lock to landscape
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    setState(() {});
  }

  void _exitFullScreen() {
    _fullScreenOverlay?.remove();
    _fullScreenOverlay = null;

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    setState(() {});
  }

  // Future<void> _exitFullScreenIfNeeded() async {
  //   try {
  //     final nav = Navigator.of(context, rootNavigator: true);
  //     if (nav.canPop()) nav.pop();
  //   } catch (_) {}
  //   await Future<void>.delayed(const Duration(milliseconds: 80));
  // }

  // Future<void> _goToPrevious() async {
  //   if (!_hasPrevious || _isChangingSource) return;
  //   _wasFullScreen = _chewieController?.isFullScreen ?? false;
  //   await _exitFullScreenIfNeeded();
  //   if (!mounted || _disposed) return;
  //   setState(() {
  //     _currentIndex--;
  //     _isLocked = false;
  //   });
  //   await _fetchAndPlay();
  //   if (_wasFullScreen && mounted && !_disposed) {
  //     await Future<void>.delayed(const Duration(milliseconds: 100));
  //     _chewieController?.enterFullScreen();
  //   }
  // }
  //
  // Future<void> _goToNext() async {
  //   if (!_hasNext || _isChangingSource) return;
  //   _wasFullScreen = _chewieController?.isFullScreen ?? false;
  //   await _exitFullScreenIfNeeded();
  //   if (!mounted || _disposed) return;
  //   setState(() {
  //     _currentIndex++;
  //     _isLocked = false;
  //   });
  //   await _fetchAndPlay();
  //   if (_wasFullScreen && mounted && !_disposed) {
  //     await Future<void>.delayed(const Duration(milliseconds: 100));
  //     _chewieController?.enterFullScreen();
  //   }
  // }

  int _resolveInitialIndex() {
    final args = widget.listArgs;
    if (args == null || args.mediaIds.isEmpty) return 0;
    final index = args.currentIndex;
    if (index < 0) return 0;
    if (index >= args.mediaIds.length) return args.mediaIds.length - 1;
    return index;
  }

  void _onActiveTileChanged() {
    if (widget.activeTileItemId.value != widget.item.id) {
      _disposePlayer(clearActiveTile: false);
    }
  }

  void _onVisibilityChanged(VisibilityInfo info) {
    final vc = _videoController;
    if (vc == null || !vc.value.isInitialized) return;
    if (info.visibleFraction < _kVideoTileMinVisibleFraction) {
      if (vc.value.isPlaying) {
        vc.pause();
        _pausedByVisibility = true;
      }
    } else if (_pausedByVisibility) {
      vc.play();
      _pausedByVisibility = false;
    }
  }

  Future<void> _fetchAndPlay() async {
    widget.activeTileItemId.value = widget.item.id;
    setState(() {
      _errorMessage = null;
      _isLoadingVideo = true;
      _isChangingSource = true;
      _displayMedia = null;
    });

    MediaFileModel? fetched;
    String? streamUrl;

    if (_currentMediaId == widget.item.id && widget.item.streamUrl.isNotEmpty) {
      streamUrl = widget.item.streamUrl;
    } else {
      final result = await locator<MediaRepository>().getMediaItem(
        _currentMediaId,
      );
      if (!mounted) return;
      if (widget.activeTileItemId.value != widget.item.id) return;
      if (result.isFailure || result.data == null) {
        final message = result.error?.message ?? 'Failed to load media';
        debugPrint(
          'Inline video: getMediaItem failed id=$_currentMediaId '
          'message=$message',
        );
        if (widget.activeTileItemId.value == widget.item.id) {
          widget.activeTileItemId.value = null;
        }
        setState(() {
          _isLoadingVideo = false;
          _isChangingSource = false;
          _errorMessage = message;
        });
        return;
      }
      fetched = result.data;
      streamUrl = fetched?.streamUrl;
    }

    if (!mounted || widget.activeTileItemId.value != widget.item.id) return;

    if (streamUrl == null || streamUrl.isEmpty) {
      debugPrint('Inline video: empty stream URL id=$_currentMediaId');
      if (widget.activeTileItemId.value == widget.item.id) {
        widget.activeTileItemId.value = null;
      }
      setState(() {
        _isLoadingVideo = false;
        _isChangingSource = false;
        _errorMessage = 'No stream URL';
      });
      return;
    }

    if (fetched != null) {
      _displayMedia = fetched;
    }

    await _initVideo(streamUrl);
    if (!mounted || widget.activeTileItemId.value != widget.item.id) return;
    setState(() {
      _isLoadingVideo = false;
      _isChangingSource = false;
    });
  }



  // void _goToPrevious() {
  //   if (!_hasPrevious || _isChangingSource) return;
  //   setState(() {
  //     _currentIndex--;
  //     _isLocked = false;
  //   });
  //   _fetchAndPlay();
  // }
  //
  // void _goToNext() {
  //   if (!_hasNext || _isChangingSource) return;
  //   setState(() {
  //     _currentIndex++;
  //     _isLocked = false;
  //   });
  //   _fetchAndPlay();
  // }

  // Future<void> _initVideo(String videoUrl) async {
  //   try {
  //     final token = await locator<SecureStorage>().getAccessToken();
  //     if (!mounted || widget.activeTileItemId.value != widget.item.id) return;
  //
  //     final headers = <String, String>{
  //       if (token != null) 'Authorization': 'Bearer $token',
  //     };
  //
  //     final vc = VideoPlayerController.networkUrl(
  //       Uri.parse(videoUrl),
  //       httpHeaders: headers,
  //     );
  //
  //     await vc.initialize();
  //
  //     if (!mounted) {
  //       vc.dispose();
  //       return;
  //     }
  //     if (widget.activeTileItemId.value != widget.item.id) {
  //       vc.dispose();
  //       return;
  //     }
  //
  //     final cc = ChewieController(
  //       videoPlayerController: vc,
  //       autoPlay: true,
  //       looping: false,
  //       allowFullScreen: true,
  //       allowMuting: true,
  //       showControlsOnInitialize: true,
  //       errorBuilder: (context, errorMessage) {
  //         return Center(
  //           child: Text(
  //             errorMessage,
  //             style: const TextStyle(color: Colors.white),
  //           ),
  //         );
  //       },
  //       routePageBuilder: (context, animation, secondaryAnimation, provider) {
  //         return AnimatedBuilder(
  //           animation: animation,
  //           builder: (context, child) {
  //             return Scaffold(
  //               resizeToAvoidBottomInset: false,
  //               body: Stack(
  //                 fit: StackFit.expand,
  //                 children: [
  //                   ColoredBox(
  //                     color: Colors.black,
  //                     child: Center(child: provider),
  //                   ),
  //                   ..._playerChromeOverlayWidgets(safeArea: true),
  //                 ],
  //               ),
  //             );
  //           },
  //         );
  //       },
  //     );
  //
  //     vc.addListener(() {
  //       if (vc.value.isInitialized &&
  //           !vc.value.isPlaying &&
  //           !vc.value.isBuffering &&
  //           vc.value.duration > Duration.zero &&
  //           vc.value.position >= vc.value.duration) {
  //         vc.seekTo(Duration.zero);
  //       }
  //     });
  //
  //     _chewieController?.dispose();
  //     _videoController?.dispose();
  //
  //     _videoController = vc;
  //     _chewieController = cc;
  //
  //     if (mounted) setState(() {});
  //   } catch (e, st) {
  //     debugPrint('Inline video init failed id=$_currentMediaId error=$e $st');
  //     _chewieController?.dispose();
  //     _videoController?.dispose();
  //     _chewieController = null;
  //     _videoController = null;
  //     if (widget.activeTileItemId.value == widget.item.id) {
  //       widget.activeTileItemId.value = null;
  //     }
  //     if (mounted) {
  //       setState(() {
  //         _isLoadingVideo = false;
  //         _isChangingSource = false;
  //         _errorMessage = 'Failed to load video';
  //       });
  //     }
  //   }
  // }



  MediaFileModel get _metaForSubtitle => _displayMedia ?? widget.item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final showPlayer =
        _chewieController != null &&
        _videoController != null &&
        !_isLoadingVideo;
    final meta = _metaForSubtitle;

    return VisibilityDetector(
      key: Key('media_video_tile_${widget.item.id}'),
      onVisibilityChanged: _onVisibilityChanged,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Material(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          elevation: 2,
          shadowColor: Colors.black26,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildMediaArea(context, l10n, showPlayer),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meta.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.visibility_outlined,
                          size: 15,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          meta.viewCount.toString(),
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.favorite_border_rounded,
                          size: 15,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          meta.likeCount.toString(),
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMediaArea(
    BuildContext context,
    AppLocalizations l10n,
    bool showPlayer,
  ) {
    if (_isLoadingVideo) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(
          color: Colors.black,
          child: Center(
            child: CircularProgressIndicator(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return _buildErrorThumbnail(context, l10n);
    }

    if (showPlayer && _chewieController != null) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Chewie(controller: _chewieController!),
            ..._playerChromeOverlayWidgets(safeArea: false),
          ],
        ),
      );
    }

    return _buildThumbnailTapToPlay(context);
  }

  /// Gradient, skip buttons, and lock — same in inline player and Chewie fullscreen.
  List<Widget> _playerChromeOverlayWidgets({required bool safeArea}) {
    return [
      Positioned.fill(
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.center,
                colors: [
                  Colors.black.withValues(alpha: 0.35),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ),
      if (_hasList && !_isLocked) ...[
        Positioned(
          left: 8,
          top: 0,
          bottom: 0,
          child: Align(
            alignment: Alignment.centerLeft,
            child: _VideoOverlayButton(
              icon: Icons.skip_previous_rounded,
              onTap: _hasPrevious && !_isChangingSource
                  ? () { unawaited(_goToPrevious()); }
                  : null,            ),
          ),
        ),
        Positioned(
          right: 8,
          top: 0,
          bottom: 0,
          child: Align(
            alignment: Alignment.centerRight,
            child: _VideoOverlayButton(
              icon: Icons.skip_next_rounded,
              onTap: _hasNext && !_isChangingSource
                  ? () { unawaited(_goToNext()); }
                  : null,            ),
          ),
        ),
      ],
      // Replace the lock button area — add a fullscreen toggle button
      if (!_isLocked)
        Positioned(
          top: safeArea ? 0 : 8,
          right: safeArea ? 0 : 8,
          child: SafeArea(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Fullscreen toggle
                Material(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: _isFullScreen ? _exitFullScreen : _enterFullScreen,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        _isFullScreen ? Icons.fullscreen_exit : Icons.fullscreen,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                // Lock button
                Material(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => setState(() => _isLocked = true),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.lock_rounded, color: Colors.white, size: 20),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      if (_isLocked) _buildLockOverlay(safeAreaUnlock: safeArea),
    ];
  }

  Widget _buildLockOverlay({bool safeAreaUnlock = false}) {
    final chip = Material(
      color: Colors.black54,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => setState(() => _isLocked = false),
        child: const Padding(
          padding: EdgeInsets.all(10),
          child: Icon(Icons.lock_open_rounded, color: Colors.white, size: 22),
        ),
      ),
    );

    final Widget unlockPositioned = safeAreaUnlock
        ? Positioned(
            top: 0,
            right: 0,
            child: SafeArea(
              child: Padding(padding: const EdgeInsets.all(8), child: chip),
            ),
          )
        : Positioned(top: 8, right: 8, child: chip);

    return Positioned.fill(
      child: Stack(
        children: [
          GestureDetector(behavior: HitTestBehavior.opaque, onTap: () {}),
          unlockPositioned,
        ],
      ),
    );
  }

  Widget _buildErrorThumbnail(BuildContext context, AppLocalizations l10n) {
    String display;
    final msg = _errorMessage;
    if (msg == null || msg == 'Error') {
      display = l10n.error_message;
    } else if (msg == 'Failed to load media') {
      display = l10n.error_load_media;
    } else if (msg == 'Media not found') {
      display = l10n.error_media_not_found;
    } else if (msg == 'No stream URL') {
      display = l10n.error_no_stream_url;
    } else if (msg == 'Failed to load video') {
      display = l10n.error_load_video;
    } else {
      display = l10n.error_message;
    }

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ColoredBox(
        color: AppColors.card,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline_rounded,
                color: AppColors.error,
                size: 40,
              ),
              const SizedBox(height: 8),
              Text(
                display,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  setState(() => _errorMessage = null);
                  _fetchAndPlay();
                },
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnailTapToPlay(BuildContext context) {
    final url = widget.item.image;

    return Material(
      color: Colors.black,
      child: InkWell(
        onTap: _fetchAndPlay,
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (url != null && url.isNotEmpty)
                CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.cover,
                  placeholder: (context, _) => Shimmer.fromColors(
                    baseColor: Theme.of(context).cardColor,
                    highlightColor: AppColors.success,
                    child: Container(color: Colors.white),
                  ),
                  errorWidget: (_, __, ___) =>
                      Image.asset(ImageAssets.noImage, fit: BoxFit.cover),
                )
              else
                Image.asset(ImageAssets.noImage, fit: BoxFit.cover),
              Center(
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VideoOverlayButton extends StatelessWidget {
  const _VideoOverlayButton({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: Colors.black.withValues(alpha: enabled ? 0.5 : 0.25),
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(
            icon,
            color: enabled ? Colors.white : Colors.white38,
            size: 28,
          ),
        ),
      ),
    );
  }
}
