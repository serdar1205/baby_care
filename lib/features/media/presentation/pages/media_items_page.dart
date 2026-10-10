import 'dart:async';
import 'dart:math';

import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/constants/strings/assets_manager.dart';
import 'package:baby_care/core/storage/secure_storage.dart';
import 'package:baby_care/core/ui/app_scaffold.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_image.dart';
import 'package:baby_care/core/ui/widgets/shimmer_skeleton.dart';
import 'package:baby_care/features/articles/presentation/widgets/category_description_slider.dart';
import 'package:baby_care/features/media/data/media_repository.dart';
import 'package:baby_care/features/media/data/models/media_file_model.dart';
import 'package:baby_care/features/media/presentation/pages/audio_player_page.dart';
import 'package:baby_care/features/media/presentation/state/media_files_cubit.dart';
import 'package:baby_care/features/media/presentation/video_playback_prefs.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

const double _kVideoTileMinVisibleFraction = 0.2;
const Duration _kTrackSwitchThrottle = Duration(milliseconds: 180);

// ─────────────────────────────────────────────────────────────────────────────
// Immutable snapshot pushed to the fullscreen OverlayEntry via ValueNotifier.
// This is the key fix: the overlay builder subscribes to the notifier instead
// of capturing mutable state from the closure, so it always renders fresh data.
// ─────────────────────────────────────────────────────────────────────────────

class _OverlaySnapshot {
  const _OverlaySnapshot({
    required this.controller,
    required this.hasList,
    required this.hasMultipleItems,
    required this.canGoPrevious,
    required this.canGoNext,
    required this.isChangingSource,
    required this.isLocked,
    required this.shuffleEnabled,
    required this.loopMode,
  });

  final ChewieController? controller;
  final bool hasList;
  final bool hasMultipleItems;
  final bool canGoPrevious;
  final bool canGoNext;
  final bool isChangingSource;
  final bool isLocked;
  final bool shuffleEnabled;
  final VideoPlaybackLoopMode loopMode;
}

// ─────────────────────────────────────────────────────────────────────────────
// Page
// ─────────────────────────────────────────────────────────────────────────────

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
  final ValueNotifier<int?> _activeTileItemId = ValueNotifier<int?>(null);

  /// Non-null while a tile's custom fullscreen overlay is open.
  /// Used so system/AppBar back exits fullscreen instead of leaving the category.
  final ValueNotifier<VoidCallback?> _exitFullScreen = ValueNotifier(null);

  @override
  void initState() {
    super.initState();
    context.read<MediaFilesCubit>().load(widget.categoryId);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _activeTileItemId.dispose();
    _exitFullScreen.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    final cubit = context.read<MediaFilesCubit>();
    final state = cubit.state;
    if (!state.hasMore || state.isLoadingMore) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      cubit.load(widget.categoryId, page: state.meta!.currentPage + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<VoidCallback?>(
      valueListenable: _exitFullScreen,
      builder: (context, exitFullScreen, _) {
        final isFullScreen = exitFullScreen != null;
        return PopScope(
          canPop: !isFullScreen,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            exitFullScreen?.call();
          },
          child: AppScaffold(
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
                        (state.errorMessage == null ||
                            state.errorMessage == 'Error')
                        ? l10n.error_load_media_files
                        : l10n.error_message;
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(text, textAlign: TextAlign.center),
                      ),
                    );
                  }
                  if (state.items.isEmpty && state.banners.isEmpty) {
                    return Center(
                      child: Text(
                        AppLocalizations.of(context)!.media_no_media_files,
                      ),
                    );
                  }

                  final audioItems = state.items
                      .where((e) => e.category?.type == 'audio')
                      .toList();
                  final audioIds = audioItems.map((e) => e.id).toList();
                  final videoItems = state.items
                      .where((e) => e.category?.type != 'audio')
                      .toList();
                  final videoIds = videoItems.map((e) => e.id).toList();
                  final itemCount =
                      state.items.length + (state.isLoadingMore ? 1 : 0);

                  return CustomScrollView(
                    controller: _scrollController,
                    slivers: [
                      if (state.banners.isNotEmpty)
                        SliverToBoxAdapter(
                          child: CategoryDescriptionSlider(
                            banners: state.banners,
                          ),
                        ),
                      if (state.items.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Text(
                              AppLocalizations.of(
                                context,
                              )!.media_no_media_files,
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate((
                              context,
                              index,
                            ) {
                              if (index >= state.items.length) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              }

                              final item = state.items[index];
                              final isAudio = item.category?.type == 'audio';
                              final audioIndex = isAudio
                                  ? audioItems.indexWhere(
                                      (e) => e.id == item.id,
                                    )
                                  : -1;
                              final videoIndex = !isAudio
                                  ? videoItems.indexWhere(
                                      (e) => e.id == item.id,
                                    )
                                  : -1;
                              final audioArgs = audioIds.isEmpty
                                  ? null
                                  : AudioPlayerListArgs(
                                      mediaIds: audioIds,
                                      currentIndex: audioIndex >= 0
                                          ? audioIndex
                                          : 0,
                                    );
                              final videoArgs = videoIds.isEmpty
                                  ? null
                                  : AudioPlayerListArgs(
                                      mediaIds: videoIds,
                                      currentIndex: videoIndex >= 0
                                          ? videoIndex
                                          : 0,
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
                                exitFullScreenNotifier: _exitFullScreen,
                              );
                            }, childCount: itemCount),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Audio tile
// ─────────────────────────────────────────────────────────────────────────────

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
          borderRadius: BorderRadius.circular(16),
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
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textPrimary,
                    ),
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

// ─────────────────────────────────────────────────────────────────────────────
// Video tile
// ─────────────────────────────────────────────────────────────────────────────

class _VideoItemTile extends StatefulWidget {
  const _VideoItemTile({
    required this.item,
    this.listArgs,
    required this.activeTileItemId,
    required this.exitFullScreenNotifier,
  });

  final MediaFileModel item;
  final AudioPlayerListArgs? listArgs;
  final ValueNotifier<int?> activeTileItemId;
  final ValueNotifier<VoidCallback?> exitFullScreenNotifier;

  @override
  State<_VideoItemTile> createState() => _VideoItemTileState();
}

class _VideoItemTileState extends State<_VideoItemTile>
    with AutomaticKeepAliveClientMixin {
  // ── controllers ───────────────────────────────────────────────────────────
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;

  // ── flags ─────────────────────────────────────────────────────────────────
  bool _disposed = false;
  bool _isLoadingVideo = false;
  bool _isChangingSource = false;
  bool _isTransitioningToNext = false;
  bool _isLocked = false;
  bool _pausedByVisibility = false;
  String? _errorMessage;
  VoidCallback? _videoListener;

  bool get _shuffleEnabled => VideoPlaybackPrefsStore.current.shuffleEnabled;
  VideoPlaybackLoopMode get _loopMode => VideoPlaybackPrefsStore.current.loopMode;

  // ── playlist ──────────────────────────────────────────────────────────────
  late int _currentIndex;
  MediaFileModel? _displayMedia;
  int _sourceRequestId = 0;
  DateTime? _lastTrackSwitchAt;

  // ── fullscreen ────────────────────────────────────────────────────────────
  OverlayEntry? _fullScreenOverlay;
  bool get _isFullScreen => _fullScreenOverlay != null;

  /// Drives the OverlayEntry's ValueListenableBuilder.
  /// Every mutable piece of state the overlay needs is packed into this
  /// snapshot and pushed whenever anything changes — no markNeedsBuild hacks.
  late final ValueNotifier<_OverlaySnapshot> _overlayNotifier;

  // ── helpers ───────────────────────────────────────────────────────────────
  List<int>? get _mediaIds => widget.listArgs?.mediaIds;

  int get _currentMediaId {
    final ids = _mediaIds;
    if (ids != null && _currentIndex >= 0 && _currentIndex < ids.length) {
      return ids[_currentIndex];
    }
    return widget.item.id;
  }

  bool get _hasList => _mediaIds != null && _mediaIds!.isNotEmpty;
  bool get _hasMultipleItems => _mediaIds != null && _mediaIds!.length > 1;
  bool get _hasPrevious => _hasList && _currentIndex > 0;
  bool get _hasNext => _hasList && _currentIndex < _mediaIds!.length - 1;

  bool get _canGoPrevious =>
      !_isLoadingVideo &&
      !_isChangingSource &&
      (_hasPrevious || (_shuffleEnabled && _hasMultipleItems));

  bool get _canGoNext =>
      !_isLoadingVideo &&
      !_isChangingSource &&
      (_hasNext || (_shuffleEnabled && _hasMultipleItems));

  _OverlaySnapshot get _snapshot => _OverlaySnapshot(
    controller: _chewieController,
    hasList: _hasList,
    hasMultipleItems: _hasMultipleItems,
    canGoPrevious: _canGoPrevious,
    canGoNext: _canGoNext,
    isChangingSource: _isChangingSource,
    isLocked: _isLocked,
    shuffleEnabled: _shuffleEnabled,
    loopMode: _loopMode,
  );

  /// Call after every state mutation that the overlay needs to reflect.
  void _pushSnapshot() {
    if (!_disposed) _overlayNotifier.value = _snapshot;
  }

  // ── lifecycle ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _currentIndex = _resolveInitialIndex();
    _overlayNotifier = ValueNotifier(_snapshot);
    widget.activeTileItemId.addListener(_onActiveTileChanged);
    VideoPlaybackPrefsStore.notifier.addListener(_onPlaybackPrefsChanged);
  }

  @override
  void dispose() {
    _disposed = true;
    final wasFullScreen = _fullScreenOverlay != null;
    _fullScreenOverlay?.remove();
    _fullScreenOverlay = null;
    if (widget.exitFullScreenNotifier.value == _exitFullScreen) {
      widget.exitFullScreenNotifier.value = null;
    }
    if (wasFullScreen) {
      unawaited(_restoreSystemUi());
    }

    widget.activeTileItemId.removeListener(_onActiveTileChanged);
    VideoPlaybackPrefsStore.notifier.removeListener(_onPlaybackPrefsChanged);

    // Must NOT set the notifier value synchronously here — dispose() can be
    // called during BuildOwner.finalizeTree (tree locked).  Defer it.
    if (widget.activeTileItemId.value == widget.item.id) {
      final n = widget.activeTileItemId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (n.value == widget.item.id) n.value = null;
      });
    }

    _overlayNotifier.dispose();
    _detachVideoListener();
    _chewieController?.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  void _onPlaybackPrefsChanged() {
    if (!mounted || _disposed) return;
    setState(() {});
    _pushSnapshot();
  }

  // ── active-tile listener ──────────────────────────────────────────────────

  void _onActiveTileChanged() {
    if (widget.activeTileItemId.value == widget.item.id) return;
    final phase = WidgetsBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks ||
        phase == SchedulerPhase.transientCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _disposed) return;
        _disposePlayer(clearActiveTile: false);
      });
    } else {
      _disposePlayer(clearActiveTile: false);
    }
  }

  // ── player management ─────────────────────────────────────────────────────

  void _detachVideoListener() {
    final vc = _videoController;
    final listener = _videoListener;
    if (vc != null && listener != null) {
      vc.removeListener(listener);
    }
    _videoListener = null;
  }

  void _disposePlayer({bool clearActiveTile = true}) {
    ++_sourceRequestId;
    _detachVideoListener();
    _chewieController?.dispose();
    _videoController?.dispose();
    _chewieController = null;
    _videoController = null;
    _pausedByVisibility = false;
    _isLoadingVideo = false;
    _isChangingSource = false;
    _isTransitioningToNext = false;
    _isLocked = false;
    _errorMessage = null;
    _displayMedia = null;
    _currentIndex = _resolveInitialIndex();
    if (clearActiveTile && widget.activeTileItemId.value == widget.item.id) {
      widget.activeTileItemId.value = null;
    }
    _pushSnapshot();
    if (mounted && !_disposed) {
      setState(() {});
      updateKeepAlive();
    }
  }

  Future<void> _initVideo(String url, {required int requestId}) async {
    final token = await locator<SecureStorage>().getAccessToken();
    if (_aborted(requestId)) return;

    final vc = VideoPlayerController.networkUrl(
      Uri.parse(url),
      httpHeaders: {if (token != null) 'Authorization': 'Bearer $token'},
    );
    try {
      await vc.initialize();
    } catch (e, st) {
      debugPrint('Inline video init error id=$_currentMediaId: $e\n$st');
      await vc.dispose();
      rethrow;
    }

    if (_aborted(requestId)) {
      vc.dispose();
      return;
    }

    final cc = ChewieController(
      videoPlayerController: vc,
      autoPlay: true,
      looping: false,
      allowFullScreen: false,
      allowMuting: true,
      showControlsOnInitialize: true,
      errorBuilder: (_, msg) => Center(
        child: Text(msg, style: const TextStyle(color: Colors.white)),
      ),
    );

    final oldCc = _chewieController;
    final oldVc = _videoController;
    _detachVideoListener();

    void listener() => _onVideoTick(vc);
    _videoListener = listener;
    vc.addListener(listener);

    _videoController = vc;
    _chewieController = cc;

    if (mounted && !_disposed && requestId == _sourceRequestId) {
      _pushSnapshot();
      setState(() {});
      updateKeepAlive();
      if (_isFullScreen) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _applyFullScreenOrientation();
        });
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        oldCc?.dispose();
        oldVc?.dispose();
      });
    } else {
      vc.removeListener(listener);
      _videoListener = null;
      oldCc?.dispose();
      oldVc?.dispose();
      vc.dispose();
      cc.dispose();
    }
  }

  void _onVideoTick(VideoPlayerController vc) {
    if (_disposed || !mounted) return;
    if (!vc.value.isInitialized) return;
    if (vc.value.isPlaying || vc.value.isBuffering) return;
    if (vc.value.duration <= Duration.zero) return;
    if (vc.value.position < vc.value.duration) return;
    if (_isChangingSource || _isTransitioningToNext) return;

    if (_loopMode == VideoPlaybackLoopMode.one) {
      unawaited(_replayCurrent(vc));
      return;
    }

    if (!_hasMultipleItems) {
      unawaited(vc.seekTo(Duration.zero));
      return;
    }

    // Default: advance to next when one exists. Shuffle / loop-all
    // also auto-advance (loop-all wraps at the end).
    final shouldAutoAdvance =
        _shuffleEnabled ||
        _hasNext ||
        _loopMode == VideoPlaybackLoopMode.all;
    if (!shouldAutoAdvance) {
      unawaited(vc.seekTo(Duration.zero));
      return;
    }

    unawaited(_handleAutoAdvance());
  }

  Future<void> _replayCurrent(VideoPlayerController vc) async {
    if (_isTransitioningToNext) return;
    _isTransitioningToNext = true;
    try {
      await vc.seekTo(Duration.zero);
      await vc.play();
    } finally {
      _isTransitioningToNext = false;
    }
  }

  Future<void> _handleAutoAdvance() async {
    final ids = _mediaIds;
    if (ids == null || ids.length <= 1) return;

    setState(() => _isTransitioningToNext = true);
    _pushSnapshot();

    try {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      if (_disposed || !mounted) return;

      if (_shuffleEnabled) {
        final nextIndex = _pickRandomIndexExcludingCurrent(ids.length);
        if (nextIndex == null) return;
        await _jumpToIndex(nextIndex);
        return;
      }

      if (_hasNext) {
        await _jumpToIndex(_currentIndex + 1);
        return;
      }

      if (_loopMode == VideoPlaybackLoopMode.all) {
        await _jumpToIndex(0);
      }
    } finally {
      if (!_disposed && mounted) {
        setState(() => _isTransitioningToNext = false);
        _pushSnapshot();
      }
    }
  }

  int? _pickRandomIndexExcludingCurrent(int length) {
    if (length <= 1) return null;

    final random = Random();
    int nextIndex;
    do {
      nextIndex = random.nextInt(length);
    } while (nextIndex == _currentIndex);

    return nextIndex;
  }

  void _cycleLoopMode() {
    if (_isChangingSource) return;

    final hasListLoop = _hasMultipleItems;
    final nextMode = switch (_loopMode) {
      VideoPlaybackLoopMode.off => VideoPlaybackLoopMode.one,
      VideoPlaybackLoopMode.one =>
        hasListLoop ? VideoPlaybackLoopMode.all : VideoPlaybackLoopMode.off,
      VideoPlaybackLoopMode.all => VideoPlaybackLoopMode.off,
    };

    VideoPlaybackPrefsStore.set(
      VideoPlaybackPrefs(
        loopMode: nextMode,
        shuffleEnabled: nextMode == VideoPlaybackLoopMode.all
            ? false
            : _shuffleEnabled,
      ),
    );
  }

  void _toggleShuffle() {
    if (_isChangingSource || !_hasMultipleItems) return;

    final enabling = !_shuffleEnabled;
    VideoPlaybackPrefsStore.set(
      VideoPlaybackPrefs(
        shuffleEnabled: enabling,
        loopMode: enabling && _loopMode == VideoPlaybackLoopMode.all
            ? VideoPlaybackLoopMode.off
            : _loopMode,
      ),
    );
  }

  Future<void> _playWithFallback(
    MediaFileModel media, {
    required int requestId,
  }) async {
    try {
      await _initVideo(media.playbackUrl, requestId: requestId);
    } catch (_) {
      if (_aborted(requestId)) return;
      if (media.streamUrl.isEmpty || media.playbackUrl == media.streamUrl) {
        _setVideoLoadError(requestId);
        return;
      }
      try {
        await _initVideo(media.streamUrl, requestId: requestId);
      } catch (_) {
        if (_aborted(requestId)) return;
        _setVideoLoadError(requestId);
      }
    }
  }

  void _setVideoLoadError(int requestId) {
    _chewieController?.dispose();
    _videoController?.dispose();
    _chewieController = null;
    _videoController = null;
    if (widget.activeTileItemId.value == widget.item.id) {
      widget.activeTileItemId.value = null;
    }
    if (mounted && !_disposed && requestId == _sourceRequestId) {
      setState(() {
        _isLoadingVideo = false;
        _isChangingSource = false;
        _errorMessage = 'Failed to load video';
      });
      _pushSnapshot();
    }
  }

  /// Returns true when this async chain should be abandoned.
  bool _aborted(int requestId) =>
      !mounted ||
      _disposed ||
      requestId != _sourceRequestId ||
      widget.activeTileItemId.value != widget.item.id;

  // ── fetch + play ──────────────────────────────────────────────────────────

  Future<void> _fetchAndPlay({int? requestId}) async {
    final rid = requestId ?? ++_sourceRequestId;
    widget.activeTileItemId.value = widget.item.id;

    if (mounted && !_disposed) {
      setState(() {
        _errorMessage = null;
        _isLoadingVideo = true;
        _isChangingSource = true;
        _displayMedia = null;
      });
      _pushSnapshot();
    }

    MediaFileModel? media;
    var fetchedFromApi = false;

    if (_currentMediaId == widget.item.id &&
        widget.item.playbackUrl.isNotEmpty) {
      media = widget.item;
    } else {
      final result = await locator<MediaRepository>().getMediaItem(
        _currentMediaId,
      );

      if (_aborted(rid)) return;

      if (result.isFailure || result.data == null) {
        final msg = result.error?.message ?? 'Failed to load media';
        debugPrint('Inline video fetch failed id=$_currentMediaId: $msg');
        if (widget.activeTileItemId.value == widget.item.id) {
          widget.activeTileItemId.value = null;
        }
        setState(() {
          _isLoadingVideo = false;
          _isChangingSource = false;
          _errorMessage = msg;
        });
        _pushSnapshot();
        return;
      }
      media = result.data;
      fetchedFromApi = true;
    }

    if (_aborted(rid)) return;

    if (media == null || media.playbackUrl.isEmpty) {
      debugPrint('Inline video: empty playback URL id=$_currentMediaId');
      if (widget.activeTileItemId.value == widget.item.id) {
        widget.activeTileItemId.value = null;
      }
      setState(() {
        _isLoadingVideo = false;
        _isChangingSource = false;
        _errorMessage = 'No stream URL';
      });
      _pushSnapshot();
      return;
    }

    if (fetchedFromApi) _displayMedia = media;

    await _playWithFallback(media, requestId: rid);

    if (!_aborted(rid)) {
      setState(() {
        _isLoadingVideo = false;
        _isChangingSource = false;
      });
      _pushSnapshot();
    }
  }

  // ── track switching ───────────────────────────────────────────────────────

  Future<void> _jumpToIndex(int index) async {
    final ids = _mediaIds;
    if (ids == null || index < 0 || index >= ids.length) return;

    final now = DateTime.now();
    if (_lastTrackSwitchAt != null &&
        now.difference(_lastTrackSwitchAt!) < _kTrackSwitchThrottle) {
      return;
    }
    _lastTrackSwitchAt = now;

    final rid = ++_sourceRequestId;
    setState(() {
      _currentIndex = index;
      _isLocked = false;
      _isChangingSource = true;
    });
    _pushSnapshot();

    await _fetchAndPlay(requestId: rid);
  }

  Future<void> _changeTrack(int delta) async {
    if (_isChangingSource) return;

    final ids = _mediaIds;
    if (ids == null || ids.isEmpty) return;

    if (_shuffleEnabled && ids.length > 1) {
      final nextIndex = _pickRandomIndexExcludingCurrent(ids.length);
      if (nextIndex == null) return;
      await _jumpToIndex(nextIndex);
      return;
    }

    if (delta < 0 && !_hasPrevious) return;
    if (delta > 0 && !_hasNext) return;

    await _jumpToIndex(_currentIndex + delta);
  }

  void _goToPrevious() => unawaited(_changeTrack(-1));
  void _goToNext() => unawaited(_changeTrack(1));

  // ── fullscreen ────────────────────────────────────────────────────────────

  void _enterFullScreen() {
    if (_chewieController == null || _isFullScreen) return;

    final overlayState = Overlay.of(context, rootOverlay: true);

    // The builder subscribes to _overlayNotifier.
    // Every _pushSnapshot() call re-renders the overlay with fresh state.
    _fullScreenOverlay = OverlayEntry(
      builder: (_) => ValueListenableBuilder<_OverlaySnapshot>(
        valueListenable: _overlayNotifier,
        builder: (_, snap, __) {
          if (snap.controller == null) return const SizedBox.shrink();
          return Material(
            color: Colors.black,
            child: SafeArea(
              top: false,
              bottom: false,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Chewie(controller: snap.controller!),
                  _FullScreenChrome(
                    snapshot: snap,
                    onExitFullScreen: _exitFullScreen,
                    onPrevious: _goToPrevious,
                    onNext: _goToNext,
                    onCycleLoopMode: _cycleLoopMode,
                    onToggleShuffle: _toggleShuffle,
                    onLock: () {
                      setState(() => _isLocked = true);
                      _pushSnapshot();
                    },
                    onUnlock: () {
                      setState(() => _isLocked = false);
                      _pushSnapshot();
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    overlayState.insert(_fullScreenOverlay!);
    widget.exitFullScreenNotifier.value = _exitFullScreen;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _applyFullScreenOrientation();
    });

    setState(() {});
    updateKeepAlive();
  }

  void _exitFullScreen() {
    _fullScreenOverlay?.remove();
    _fullScreenOverlay = null;
    if (widget.exitFullScreenNotifier.value == _exitFullScreen) {
      widget.exitFullScreenNotifier.value = null;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _disposed) return;
      unawaited(_restoreSystemUi());
    });
    if (mounted && !_disposed) {
      setState(() {});
      updateKeepAlive();
    }
  }

  List<DeviceOrientation> _orientationsForCurrentVideo() {
    final vc = _videoController;
    if (vc == null || !vc.value.isInitialized) {
      return [
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ];
    }
    final size = vc.value.size;
    if (size.width >= size.height) {
      return [
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ];
    }
    return [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown];
  }

  void _applyFullScreenOrientation() {
    if (!mounted || _disposed || !_isFullScreen) return;
    unawaited(
      SystemChrome.setPreferredOrientations(_orientationsForCurrentVideo()),
    );
    unawaited(
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky),
    );
  }

  Future<void> _restoreSystemUi() async {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  // ── visibility ────────────────────────────────────────────────────────────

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

  // ── misc ──────────────────────────────────────────────────────────────────

  int _resolveInitialIndex() {
    final args = widget.listArgs;
    if (args == null || args.mediaIds.isEmpty) return 0;
    final i = args.currentIndex;
    if (i < 0) return 0;
    if (i >= args.mediaIds.length) return args.mediaIds.length - 1;
    return i;
  }

  MediaFileModel get _metaForSubtitle => _displayMedia ?? widget.item;

  @override
  bool get wantKeepAlive => _chewieController != null || _isFullScreen;

  // ── build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    super.build(context);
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
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── media area ────────────────────────────────────────────────────────────

  Widget _buildMediaArea(
    BuildContext context,
    AppLocalizations l10n,
    bool showPlayer,
  ) {
    if (_isFullScreen) {
      return const AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(color: Colors.black),
      );
    }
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
    if (_errorMessage != null) return _buildErrorThumbnail(context, l10n);
    if (showPlayer && _chewieController != null) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Chewie(controller: _chewieController!),
            // Inline chrome reads directly from the tile's setState — correct
            // because it lives inside the tile's own subtree.
            _InlineChrome(
              hasList: _hasList,
              hasMultipleItems: _hasMultipleItems,
              canGoPrevious: _canGoPrevious,
              canGoNext: _canGoNext,
              isChangingSource: _isChangingSource,
              isLocked: _isLocked,
              shuffleEnabled: _shuffleEnabled,
              loopMode: _loopMode,
              onEnterFullScreen: _enterFullScreen,
              onPrevious: _goToPrevious,
              onNext: _goToNext,
              onCycleLoopMode: _cycleLoopMode,
              onToggleShuffle: _toggleShuffle,
              onLock: () => setState(() => _isLocked = true),
              onUnlock: () => setState(() => _isLocked = false),
            ),
          ],
        ),
      );
    }
    return _buildThumbnailTapToPlay(context);
  }

  Widget _buildErrorThumbnail(BuildContext context, AppLocalizations l10n) {
    final msg = _errorMessage;
    final String display;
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
                  unawaited(_fetchAndPlay());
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
        onTap: () => unawaited(_fetchAndPlay()),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (url != null && url.isNotEmpty)
                CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.cover,
                  placeholder: (ctx, _) => Shimmer.fromColors(
                    baseColor: Theme.of(ctx).cardColor,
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

// ─────────────────────────────────────────────────────────────────────────────
// Inline chrome — inside tile subtree, setState works normally
// ─────────────────────────────────────────────────────────────────────────────

class _InlineChrome extends StatelessWidget {
  const _InlineChrome({
    required this.hasList,
    required this.hasMultipleItems,
    required this.canGoPrevious,
    required this.canGoNext,
    required this.isChangingSource,
    required this.isLocked,
    required this.shuffleEnabled,
    required this.loopMode,
    required this.onEnterFullScreen,
    required this.onPrevious,
    required this.onNext,
    required this.onCycleLoopMode,
    required this.onToggleShuffle,
    required this.onLock,
    required this.onUnlock,
  });

  final bool hasList;
  final bool hasMultipleItems;
  final bool canGoPrevious;
  final bool canGoNext;
  final bool isChangingSource;
  final bool isLocked;
  final bool shuffleEnabled;
  final VideoPlaybackLoopMode loopMode;
  final VoidCallback onEnterFullScreen;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onCycleLoopMode;
  final VoidCallback onToggleShuffle;
  final VoidCallback onLock;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: buildChrome(
        hasList: hasList,
        hasMultipleItems: hasMultipleItems,
        canGoPrevious: canGoPrevious,
        canGoNext: canGoNext,
        isChangingSource: isChangingSource,
        isLocked: isLocked,
        shuffleEnabled: shuffleEnabled,
        loopMode: loopMode,
        isFullScreen: false,
        onFullScreenToggle: onEnterFullScreen,
        onPrevious: onPrevious,
        onNext: onNext,
        onCycleLoopMode: onCycleLoopMode,
        onToggleShuffle: onToggleShuffle,
        onLock: onLock,
        onUnlock: onUnlock,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Fullscreen chrome — rendered by ValueListenableBuilder inside OverlayEntry
// ─────────────────────────────────────────────────────────────────────────────

class _FullScreenChrome extends StatelessWidget {
  const _FullScreenChrome({
    required this.snapshot,
    required this.onExitFullScreen,
    required this.onPrevious,
    required this.onNext,
    required this.onCycleLoopMode,
    required this.onToggleShuffle,
    required this.onLock,
    required this.onUnlock,
  });

  final _OverlaySnapshot snapshot;
  final VoidCallback onExitFullScreen;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onCycleLoopMode;
  final VoidCallback onToggleShuffle;
  final VoidCallback onLock;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: buildChrome(
        hasList: snapshot.hasList,
        hasMultipleItems: snapshot.hasMultipleItems,
        canGoPrevious: snapshot.canGoPrevious,
        canGoNext: snapshot.canGoNext,
        isChangingSource: snapshot.isChangingSource,
        isLocked: snapshot.isLocked,
        shuffleEnabled: snapshot.shuffleEnabled,
        loopMode: snapshot.loopMode,
        isFullScreen: true,
        onFullScreenToggle: onExitFullScreen,
        onPrevious: onPrevious,
        onNext: onNext,
        onCycleLoopMode: onCycleLoopMode,
        onToggleShuffle: onToggleShuffle,
        onLock: onLock,
        onUnlock: onUnlock,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared chrome builder — pure function, no state access
// ─────────────────────────────────────────────────────────────────────────────

@visibleForTesting
List<Widget> buildChrome({
  required bool hasList,
  required bool hasMultipleItems,
  required bool canGoPrevious,
  required bool canGoNext,
  required bool isChangingSource,
  required bool isLocked,
  required bool shuffleEnabled,
  required VideoPlaybackLoopMode loopMode,
  required bool isFullScreen,
  required VoidCallback onFullScreenToggle,
  required VoidCallback onPrevious,
  required VoidCallback onNext,
  required VoidCallback onCycleLoopMode,
  required VoidCallback onToggleShuffle,
  required VoidCallback onLock,
  required VoidCallback onUnlock,
}) {
  final loopIcon = loopMode == VideoPlaybackLoopMode.one
      ? Icons.repeat_one_rounded
      : Icons.repeat_rounded;
  final loopActive = loopMode != VideoPlaybackLoopMode.off;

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
    if (hasList && !isLocked) ...[
      Positioned(
        left: 8,
        top: 0,
        bottom: 0,
        child: Align(
          alignment: Alignment.centerLeft,
          child: _VideoOverlayButton(
            icon: Icons.skip_previous_rounded,
            onTap: canGoPrevious ? onPrevious : null,
          ),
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
            onTap: canGoNext ? onNext : null,
          ),
        ),
      ),
    ],
    if (!isLocked)
      Positioned(
        top: isFullScreen ? 0 : 8,
        right: isFullScreen ? 0 : 8,
        child: SafeArea(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasMultipleItems) ...[
                _ChromeButton(
                  icon: loopIcon,
                  active: loopActive,
                  onTap: isChangingSource ? null : onCycleLoopMode,
                ),
                const SizedBox(width: 4),
                _ChromeButton(
                  icon: Icons.shuffle_rounded,
                  active: shuffleEnabled,
                  onTap: isChangingSource ? null : onToggleShuffle,
                ),
                const SizedBox(width: 4),
              ],
              _ChromeButton(
                icon: isFullScreen ? Icons.fullscreen_exit : Icons.fullscreen,
                onTap: onFullScreenToggle,
              ),
              const SizedBox(width: 4),
              _ChromeButton(icon: Icons.lock_rounded, onTap: onLock),
            ],
          ),
        ),
      ),
    if (isLocked) _LockOverlay(safeArea: isFullScreen, onUnlock: onUnlock),
  ];
}

// ─────────────────────────────────────────────────────────────────────────────
// Small reusable widgets
// ─────────────────────────────────────────────────────────────────────────────

class _LockOverlay extends StatelessWidget {
  const _LockOverlay({required this.safeArea, required this.onUnlock});

  final bool safeArea;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final chip = Material(
      color: Colors.black54,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onUnlock,
        child: const Padding(
          padding: EdgeInsets.all(10),
          child: Icon(Icons.lock_open_rounded, color: Colors.white, size: 22),
        ),
      ),
    );

    final Widget positioned = safeArea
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
          positioned,
        ],
      ),
    );
  }
}

class _ChromeButton extends StatelessWidget {
  const _ChromeButton({required this.icon, this.onTap, this.active = false});

  final IconData icon;
  final VoidCallback? onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black45,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(
            icon,
            color: active ? AppColors.primary : Colors.white,
            size: 20,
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
