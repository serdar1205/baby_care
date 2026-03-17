import 'dart:async';
import 'dart:math';

import 'package:audio_session/audio_session.dart';
import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/app_logo.dart';
import 'package:baby_care/features/media/data/media_repository.dart';
import 'package:baby_care/features/media/data/models/media_file_model.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

class AudioPlayerListArgs {
  const AudioPlayerListArgs({
    required this.mediaIds,
    required this.currentIndex,
  });

  final List<int> mediaIds;
  final int currentIndex;
}

class AudioPlayerPage extends StatefulWidget {
  const AudioPlayerPage({
    super.key,
    required this.mediaId,
    this.listArgs,
  });

  final int mediaId;
  final AudioPlayerListArgs? listArgs;

  @override
  State<AudioPlayerPage> createState() => _AudioPlayerPageState();
}

class _AudioPlayerPageState extends State<AudioPlayerPage> {
  final AudioPlayer _player = AudioPlayer();

  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<PlayerState>? _playerStateSubscription;

  MediaFileModel? _media;
  late int _currentIndex;

  Duration _position = Duration.zero;
  Duration? _duration;

  bool _isLoading = true;
  bool _isLiking = false;
  bool _shuffleEnabled = false;
  bool _isTransitioningToNext = false; // only for auto-advance
  bool _isChangingSource = false; // for any source change

  String? _errorMessage;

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
    _listenToPlayer();
    unawaited(_fetchAndPlay());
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
    await _loadMediaById(_currentMediaId, autoPlay: false);
  }

  Future<void> _loadMediaById(
      int id, {
        required bool autoPlay,
      }) async {
    if (!mounted) return;

    setState(() {
      _errorMessage = null;
      _isLoading = true;
      _isChangingSource = true;
      _media = null;
      _position = Duration.zero;
      _duration = null;
    });

    try {
      try {
        await _player.stop();
      } catch (_) {}

      final result = await locator<MediaRepository>().getMediaItem(id);
      if (!mounted) return;

      if (result.isFailure) {
        setState(() {
          _errorMessage = result.error?.message ?? 'Failed to load media';
          _isLoading = false;
        });
        return;
      }

      final media = result.data;
      if (media == null) {
        setState(() {
          _errorMessage = 'Media not found';
          _isLoading = false;
        });
        return;
      }

      setState(() {
        _media = media;
      });

      await _initAudio(autoPlay: autoPlay);
    } finally {
      if (!mounted) return;
      setState(() {
        _isChangingSource = false;
      });
    }
  }

  Future<void> _initAudio({required bool autoPlay}) async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
    } catch (_) {}

    await _loadSource(autoPlay: autoPlay);
  }

  Future<void> _loadSource({required bool autoPlay}) async {
    final media = _media;

    if (media == null || media.streamUrl.isEmpty) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'No stream URL';
        _isLoading = false;
      });
      return;
    }

    try {
      await _player.setUrl(media.streamUrl);

      if (!mounted) return;
      setState(() {
        _errorMessage = null;
        _isLoading = false;
        _position = Duration.zero;
        _duration = _player.duration;
      });

      if (autoPlay) {
        unawaited(_player.play());
      }
    } on MissingPluginException {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Audio plugin not loaded. Stop the app and run again.';
        _isLoading = false;
      });
    } on PlayerException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message ?? 'Failed to load audio';
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to load audio';
        _isLoading = false;
      });
    }
  }
  Future<void> _goToPrevious() async {
    if (!_canGoPrevious) return;

    final ids = _mediaIds;
    if (ids == null || ids.isEmpty) return;

    final wasPlaying =
        _player.playing && _player.processingState != ProcessingState.completed;

    if (_shuffleEnabled && ids.length > 1) {
      final nextIndex = _pickRandomIndexExcludingCurrent(ids.length);
      if (nextIndex == null) return;

      setState(() {
        _currentIndex = nextIndex;
      });

      await _loadMediaById(ids[_currentIndex], autoPlay: wasPlaying);
      return;
    }

    if (!_hasPrevious) return;

    setState(() {
      _currentIndex--;
    });

    await _loadMediaById(_currentMediaId, autoPlay: wasPlaying);
  }

  Future<void> _goToNext() async {
    if (!_canGoNext) return;

    final ids = _mediaIds;
    if (ids == null || ids.isEmpty) return;

    final wasPlaying =
        _player.playing && _player.processingState != ProcessingState.completed;

    if (_shuffleEnabled && ids.length > 1) {
      final nextIndex = _pickRandomIndexExcludingCurrent(ids.length);
      if (nextIndex == null) return;

      setState(() {
        _currentIndex = nextIndex;
      });

      await _loadMediaById(ids[_currentIndex], autoPlay: wasPlaying);
      return;
    }

    if (!_hasNext) return;

    setState(() {
      _currentIndex++;
    });

    await _loadMediaById(_currentMediaId, autoPlay: wasPlaying);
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

  Future<void> _cycleLoopMode() async {
    if (_isChangingSource) return;

    final hasListLoop = _hasMultipleItems;

    final nextMode = switch (_player.loopMode) {
      LoopMode.off => LoopMode.one,
      LoopMode.one => hasListLoop ? LoopMode.all : LoopMode.off,
      LoopMode.all => LoopMode.off,
    };

    await _player.setLoopMode(nextMode);

    if (!mounted) return;

    if (nextMode == LoopMode.all && _shuffleEnabled) {
      setState(() {
        _shuffleEnabled = false;
      });
    } else {
      setState(() {});
    }
  }

  Future<void> _toggleShuffle() async {
    if (_isChangingSource) return;

    final enabling = !_shuffleEnabled;

    if (enabling && _player.loopMode == LoopMode.all) {
      await _player.setLoopMode(LoopMode.off);
    }

    if (!mounted) return;
    setState(() {
      _shuffleEnabled = enabling;
    });
  }

  Future<void> _toggleLike() async {
    final media = _media;
    if (media == null || _isLiking) return;

    setState(() {
      _isLiking = true;
    });

    final result = await locator<MediaRepository>().toggleLike(media.id);
    if (!mounted) return;

    setState(() {
      _isLiking = false;
    });

    if (result.isSuccess && result.data != null) {
      setState(() {
        _media = media.copyWith(
          likeCount: result.data!.likeCount,
          isLiked: result.data!.isLiked,
        );
      });
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.error_message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _listenToPlayer() {
    _positionSubscription = _player.positionStream.listen((position) {
      if (!mounted) return;
      setState(() {
        _position = position;
      });
    });

    _durationSubscription = _player.durationStream.listen((duration) {
      if (!mounted) return;
      setState(() {
        _duration = duration;
      });
    });

    _playerStateSubscription = _player.playerStateStream.listen((state) {
      if (!mounted) return;

      setState(() {});

      if (state.processingState != ProcessingState.completed) return;
      if (_isChangingSource || _isTransitioningToNext) return;

      if (_player.loopMode == LoopMode.one) return;
      if (!_hasMultipleItems) return;

      final shouldAutoAdvance =
          _shuffleEnabled || _player.loopMode == LoopMode.all;

      if (!shouldAutoAdvance) return;

      unawaited(_handleAutoAdvance());
    });
  }

  Future<void> _handleAutoAdvance() async {
    final ids = _mediaIds;
    if (ids == null || ids.length <= 1) return;

    setState(() {
      _isTransitioningToNext = true;
    });

    try {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      if (!mounted) return;

      if (_shuffleEnabled) {
        final nextIndex = _pickRandomIndexExcludingCurrent(ids.length);
        if (nextIndex == null) return;

        setState(() {
          _currentIndex = nextIndex;
        });

        await _loadMediaById(ids[_currentIndex], autoPlay: true);
        return;
      }

      if (_player.loopMode == LoopMode.all) {
        if (_currentIndex >= ids.length - 1) {
          setState(() {
            _currentIndex = 0;
          });
          await _loadMediaById(ids[0], autoPlay: true);
        } else {
          setState(() {
            _currentIndex++;
          });
          await _loadMediaById(_currentMediaId, autoPlay: true);
        }
      }
    } finally {
      if (!mounted) return;
      setState(() {
        _isTransitioningToNext = false;
      });
    }
  }

  Future<void> _playPause() async {
    if (_isLoading || _isChangingSource) return;

    final state = _player.processingState;

    try {
      if (state == ProcessingState.completed) {
        await _player.seek(Duration.zero);
        unawaited(_player.play());
        return;
      }

      if (_player.playing) {
        await _player.pause();
      } else {
        unawaited(_player.play());
      }
    } on PlayerException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message ?? 'Failed to play audio';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to play audio';
      });
    }
  }

  void _seekTo(Duration position) {
    unawaited(_player.seek(position));
  }

  String _formatDuration(Duration? duration) {
    if (duration == null) return '--:--';

    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');

    if (hours > 0) {
      return '$hours:$minutes:$seconds';
    }

    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _playerStateSubscription?.cancel();
    unawaited(_player.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = _media?.title ?? l10n.media_audio;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        actions: const [
          AppLogo(),
          SizedBox(width: 12),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF8F9FF),
              Color(0xFFEFF1FF),
            ],
          ),
        ),
        child: SafeArea(
          child: _errorMessage != null
              ? _buildError(context)
              : _isLoading || _media == null
              ? const Center(child: CircularProgressIndicator())
              : _buildPlayer(context),
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final String display;
    switch (_errorMessage) {
      case null:
      case 'Error':
        display = l10n.error_message;
      case 'Failed to load media':
        display = l10n.error_load_media;
      case 'Media not found':
        display = l10n.error_media_not_found;
      case 'No stream URL':
        display = l10n.error_no_stream_url;
      case 'Failed to load audio':
      case 'Failed to play audio':
        display = l10n.error_load_audio;
      default:
        display = l10n.error_message;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: AppColors.error,
            ),
            const SizedBox(height: 16),
            Text(
              display,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayer(BuildContext context) {
    final duration = _duration ?? Duration.zero;
    final totalSeconds = duration.inSeconds;
    final sliderValue = totalSeconds > 0
        ? (_position.inSeconds / totalSeconds).clamp(0.0, 1.0)
        : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        children: [
          const SizedBox(height: 20),
          _buildArtwork(),
          const SizedBox(height: 32),
          Text(
            _media!.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
              color: AppColors.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          if (_media!.category != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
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
          const SizedBox(height: 28),
          _buildStats(),
          const SizedBox(height: 32),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 6,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
              overlayShape: SliderComponentShape.noOverlay,
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.border,
              thumbColor: AppColors.primary,
            ),
            child: Slider(
              value: sliderValue,
              onChanged: totalSeconds > 0 && !_isChangingSource
                  ? (value) {
                final seconds = (value * totalSeconds).round();
                _seekTo(Duration(seconds: seconds));
              }
                  : null,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDuration(_position),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textHint,
                ),
              ),
              Text(
                _formatDuration(_duration),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textHint,
                ),
              ),
            ],
          ),
          const SizedBox(height: 36),
          _buildPlaybackControls(),
        ],
      ),
    );
  }

  Widget _buildPlaybackControls() {
    final loopMode = _player.loopMode;
    final showShuffle = _hasMultipleItems;

    final IconData loopIcon = loopMode == LoopMode.one
        ? Icons.repeat_one_rounded
        : Icons.repeat_rounded;

    final Color loopColor =
    loopMode == LoopMode.off ? AppColors.textHint : AppColors.primary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: _isChangingSource ? null : _cycleLoopMode,
          icon: Icon(
            loopIcon,
            size: 28,
            color: loopColor,
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: _canGoPrevious ? _goToPrevious : null,
          icon: Icon(
            Icons.skip_previous_rounded,
            size: 40,
            color: _canGoPrevious ? AppColors.primary : AppColors.textHint,
          ),
        ),
        const SizedBox(width: 16),
        _buildPlayPauseButton(),
        const SizedBox(width: 16),
        IconButton(
          onPressed: _canGoNext ? _goToNext : null,
          icon: Icon(
            Icons.skip_next_rounded,
            size: 40,
            color: _canGoNext ? AppColors.primary : AppColors.textHint,
          ),
        ),
        const SizedBox(width: 8),
        if (showShuffle)
          IconButton(
            onPressed: _isChangingSource ? null : _toggleShuffle,
            icon: Icon(
              Icons.shuffle_rounded,
              size: 28,
              color: _shuffleEnabled ? AppColors.primary : AppColors.textHint,
            ),
          ),
      ],
    );
  }

  Widget _buildArtwork() {
    return Container(
      width: 240,
      height: 240,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withOpacity(0.15),
            AppColors.primary.withOpacity(0.05),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.25),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: const Center(
        child: Icon(
          Icons.graphic_eq_rounded,
          size: 64,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildStats() {
    final media = _media!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _StatChip(
          icon: Icons.visibility_outlined,
          value: media.viewCount.toString(),
        ),
        const SizedBox(width: 16),
        InkWell(
          onTap: _isLiking ? null : _toggleLike,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  media.isLiked
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: 18,
                  color: media.isLiked
                      ? AppColors.accentPink
                      : AppColors.textHint,
                ),
                const SizedBox(width: 6),
                if (_isLiking)
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  Text(
                    media.likeCount.toString(),
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlayPauseButton() {
    final processingState = _player.processingState;

    final isBusy = _isLoading ||
        _isChangingSource ||
        processingState == ProcessingState.loading ||
        processingState == ProcessingState.buffering;

    final isCompleted = processingState == ProcessingState.completed;
    final showPause = _player.playing && !isCompleted && !isBusy;

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primary.withOpacity(0.85),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.4),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: isBusy ? null : _playPause,
          child: SizedBox(
            width: 84,
            height: 84,
            child: Center(
              child: isBusy
                  ? const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : Icon(
                showPause
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                size: 44,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.value,
  });

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}