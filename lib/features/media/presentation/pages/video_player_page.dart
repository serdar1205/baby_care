import 'dart:async';
import 'dart:math';

import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/storage/secure_storage.dart';
import 'package:baby_care/core/ui/app_scaffold.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/splash_background.dart';
import 'package:baby_care/features/media/data/media_repository.dart';
import 'package:baby_care/features/media/data/models/media_file_model.dart';
import 'package:baby_care/features/media/presentation/pages/audio_player_page.dart'
    show AudioPlayerListArgs;
import 'package:baby_care/features/media/presentation/video_playback_prefs.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerPage extends StatefulWidget {
  const VideoPlayerPage({super.key, required this.mediaId, this.listArgs});

  final int mediaId;
  final AudioPlayerListArgs? listArgs;

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  MediaFileModel? _media;
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  Timer? _timeoutTimer;
  VoidCallback? _videoListener;

  bool _isLoading = true;
  bool _isLocked = false;
  bool _isChangingSource = false;
  bool _isTransitioningToNext = false;
  String? _errorMessage;

  late int _currentIndex;

  bool get _shuffleEnabled => VideoPlaybackPrefsStore.current.shuffleEnabled;
  VideoPlaybackLoopMode get _loopMode => VideoPlaybackPrefsStore.current.loopMode;

  List<int>? get _mediaIds => widget.listArgs?.mediaIds;

  int get _currentMediaId {
    final ids = _mediaIds;
    if (ids != null && _currentIndex >= 0 && _currentIndex < ids.length) {
      return ids[_currentIndex];
    }
    return widget.mediaId;
  }

  bool get _hasList => _mediaIds != null && _mediaIds!.isNotEmpty;
  bool get _hasMultipleItems => _mediaIds != null && _mediaIds!.length > 1;
  bool get _hasPrevious => _hasList && _currentIndex > 0;
  bool get _hasNext => _hasList && _currentIndex < _mediaIds!.length - 1;

  bool get _canGoPrevious =>
      !_isLoading &&
      !_isChangingSource &&
      (_hasPrevious || (_shuffleEnabled && _hasMultipleItems));

  bool get _canGoNext =>
      !_isLoading &&
      !_isChangingSource &&
      (_hasNext || (_shuffleEnabled && _hasMultipleItems));

  @override
  void initState() {
    super.initState();
    _currentIndex = _resolveInitialIndex();
    VideoPlaybackPrefsStore.notifier.addListener(_onPlaybackPrefsChanged);
    unawaited(_fetchAndPlay());
  }

  void _onPlaybackPrefsChanged() {
    if (!mounted) return;
    setState(() {});
  }

  int _resolveInitialIndex() {
    final args = widget.listArgs;
    if (args == null || args.mediaIds.isEmpty) return 0;
    final index = args.currentIndex;
    if (index < 0) return 0;
    if (index >= args.mediaIds.length) return args.mediaIds.length - 1;
    return index;
  }

  Future<void> _fetchAndPlay() async {
    setState(() {
      _errorMessage = null;
      _isLoading = true;
      _isChangingSource = true;
      _media = null;
    });

    final result = await locator<MediaRepository>().getMediaItem(
      _currentMediaId,
    );

    if (!mounted) return;

    if (result.isFailure) {
      setState(() {
        _errorMessage = result.error?.message ?? 'Failed to load media';
        _isLoading = false;
        _isChangingSource = false;
      });
      return;
    }

    final media = result.data;
    if (media == null || media.playbackUrl.isEmpty) {
      setState(() {
        _errorMessage = media == null ? 'Media not found' : 'No stream URL';
        _isLoading = false;
        _isChangingSource = false;
      });
      return;
    }

    setState(() => _media = media);
    await _playWithFallback(media);
    if (mounted) setState(() => _isChangingSource = false);
  }

  Future<void> _playWithFallback(MediaFileModel media) async {
    try {
      await _initVideo(media.playbackUrl);
    } catch (_) {
      if (media.streamUrl.isEmpty || media.playbackUrl == media.streamUrl) {
        _setVideoLoadError();
        return;
      }
      try {
        await _initVideo(media.streamUrl);
      } catch (_) {
        _setVideoLoadError();
      }
    }
  }

  void _setVideoLoadError() {
    _detachVideoListener();
    _chewieController?.dispose();
    _videoController?.dispose();
    _chewieController = null;
    _videoController = null;

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _errorMessage = 'Failed to load video';
    });
  }

  void _detachVideoListener() {
    final vc = _videoController;
    final listener = _videoListener;
    if (vc != null && listener != null) {
      vc.removeListener(listener);
    }
    _videoListener = null;
  }

  Future<void> _initVideo(String videoUrl) async {
    _timeoutTimer?.cancel();
    _detachVideoListener();

    final token = await locator<SecureStorage>().getAccessToken();
    final headers = <String, String>{
      if (token != null) 'Authorization': 'Bearer $token',
    };

    final vc = VideoPlayerController.networkUrl(
      Uri.parse(videoUrl),
      httpHeaders: headers,
    );

    try {
      await vc.initialize();
    } catch (_) {
      await vc.dispose();
      rethrow;
    }

    if (!mounted) {
      await vc.dispose();
      return;
    }

    final cc = ChewieController(
      videoPlayerController: vc,
      autoPlay: true,
      looping: false,
      allowFullScreen: true,
      allowMuting: true,
      // Hide overflow options menu (three dots) to avoid overlap with
      // top-right lock control in fullscreen landscape.
      showOptions: false,
      showControlsOnInitialize: true,
      errorBuilder: (context, errorMessage) {
        return Center(
          child: Text(
            errorMessage,
            style: const TextStyle(color: Colors.white),
          ),
        );
      },
    );

    void listener() => _onVideoTick(vc);
    _videoListener = listener;
    vc.addListener(listener);

    _chewieController?.dispose();
    _videoController?.dispose();

    _videoController = vc;
    _chewieController = cc;

    setState(() => _isLoading = false);
  }

  void _onVideoTick(VideoPlayerController vc) {
    if (!mounted) return;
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
        _shuffleEnabled || _hasNext || _loopMode == VideoPlaybackLoopMode.all;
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

    try {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      if (!mounted) return;

      if (_shuffleEnabled) {
        final nextIndex = _pickRandomIndexExcludingCurrent(ids.length);
        if (nextIndex == null) return;

        setState(() => _currentIndex = nextIndex);
        await _fetchAndPlay();
        return;
      }

      if (_hasNext) {
        setState(() => _currentIndex++);
        await _fetchAndPlay();
        return;
      }

      if (_loopMode == VideoPlaybackLoopMode.all) {
        setState(() => _currentIndex = 0);
        await _fetchAndPlay();
      }
    } finally {
      if (mounted) {
        setState(() => _isTransitioningToNext = false);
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

  void _goToPrevious() {
    if (!_canGoPrevious) return;

    final ids = _mediaIds;
    if (ids == null || ids.isEmpty) return;

    if (_shuffleEnabled && ids.length > 1) {
      final nextIndex = _pickRandomIndexExcludingCurrent(ids.length);
      if (nextIndex == null) return;
      setState(() => _currentIndex = nextIndex);
      unawaited(_fetchAndPlay());
      return;
    }

    if (!_hasPrevious) return;
    setState(() => _currentIndex--);
    unawaited(_fetchAndPlay());
  }

  void _goToNext() {
    if (!_canGoNext) return;

    final ids = _mediaIds;
    if (ids == null || ids.isEmpty) return;

    if (_shuffleEnabled && ids.length > 1) {
      final nextIndex = _pickRandomIndexExcludingCurrent(ids.length);
      if (nextIndex == null) return;
      setState(() => _currentIndex = nextIndex);
      unawaited(_fetchAndPlay());
      return;
    }

    if (!_hasNext) return;
    setState(() => _currentIndex++);
    unawaited(_fetchAndPlay());
  }

  @override
  void dispose() {
    VideoPlaybackPrefsStore.notifier.removeListener(_onPlaybackPrefsChanged);
    _timeoutTimer?.cancel();
    _detachVideoListener();
    _chewieController?.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = _media?.title ?? l10n.media_video;

    return SplashBackground(
      child: AppScaffold(
        title: title,
        child: SafeArea(
          child: Stack(
            children: [_buildBody(), if (_isLocked) _buildLockOverlay()],
          ),
        ),
      ),
    );
  }

  Widget _buildLockOverlay() {
    return Positioned.fill(
      child: Stack(
        children: [
          GestureDetector(behavior: HitTestBehavior.opaque, onTap: () {}),
          Positioned(
            top: 12,
            right: 12,
            child: SafeArea(
              child: Material(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(24),
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => setState(() => _isLocked = false),
                  child: const Padding(
                    padding: EdgeInsets.all(10),
                    child: Icon(
                      Icons.lock_open_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_errorMessage != null) return _buildError(context);
    if (_isLoading || _media == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        const SizedBox(height: 16),
        _buildVideoCard(),
        const SizedBox(height: 12),
        Expanded(child: _buildContentCard()),
      ],
    );
  }

  Widget _buildVideoCard() {
    final loopIcon = _loopMode == VideoPlaybackLoopMode.one
        ? Icons.repeat_one_rounded
        : Icons.repeat_rounded;
    final loopActive = _loopMode != VideoPlaybackLoopMode.off;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 30,
              offset: const Offset(0, 15),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            alignment: Alignment.center,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Chewie(controller: _chewieController!),
              ),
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
                  child: _VideoOverlayButton(
                    icon: Icons.skip_previous_rounded,
                    onTap: _canGoPrevious ? _goToPrevious : null,
                  ),
                ),
                Positioned(
                  right: 8,
                  child: _VideoOverlayButton(
                    icon: Icons.skip_next_rounded,
                    onTap: _canGoNext ? _goToNext : null,
                  ),
                ),
              ],
              if (!_isLocked)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_hasMultipleItems) ...[
                        _ChromeIconButton(
                          icon: loopIcon,
                          active: loopActive,
                          onTap: _isChangingSource ? null : _cycleLoopMode,
                        ),
                        const SizedBox(width: 4),
                        _ChromeIconButton(
                          icon: Icons.shuffle_rounded,
                          active: _shuffleEnabled,
                          onTap: _isChangingSource ? null : _toggleShuffle,
                        ),
                        const SizedBox(width: 4),
                      ],
                      Material(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => setState(() => _isLocked = true),
                          child: const Padding(
                            padding: EdgeInsets.all(8),
                            child: Icon(
                              Icons.lock_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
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

  Widget _buildContentCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _media!.title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            if (_media!.category != null)
              Align(
                alignment: Alignment.center,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    _media!.category!.title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String display;
    if (_errorMessage == null || _errorMessage == 'Error') {
      display = l10n.error_message;
    } else if (_errorMessage == 'Failed to load media') {
      display = l10n.error_load_media;
    } else if (_errorMessage == 'Media not found') {
      display = l10n.error_media_not_found;
    } else if (_errorMessage == 'No stream URL') {
      display = l10n.error_no_stream_url;
    } else if (_errorMessage == 'Failed to load video') {
      display = l10n.error_load_video;
    } else {
      display = l10n.error_message;
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(
              display,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _fetchAndPlay, child: Text(l10n.retry)),
          ],
        ),
      ),
    );
  }
}

class _ChromeIconButton extends StatelessWidget {
  const _ChromeIconButton({
    required this.icon,
    required this.active,
    this.onTap,
  });

  final IconData icon;
  final bool active;
  final VoidCallback? onTap;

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
