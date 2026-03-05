import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:baby_care/core/ui/widgets/app_logo.dart';
import 'package:baby_care/features/media/data/media_repository.dart';
import 'package:baby_care/features/media/data/models/media_file_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

/// Extra data for next/previous navigation. Pass when opening from a list.
class AudioPlayerListArgs {
  const AudioPlayerListArgs({
    required this.mediaIds,
    required this.currentIndex,
  });

  final List<int> mediaIds;
  final int currentIndex;
}

class AudioPlayerPage extends StatefulWidget {
  const AudioPlayerPage({super.key, required this.mediaId, this.listArgs});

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
  StreamSubscription<PlayerException>? _errorSubscription;

  MediaFileModel? _media;
  late int _currentIndex;
  Duration _position = Duration.zero;
  Duration? _duration;
  bool _isLoading = true;
  String? _errorMessage;

  List<int>? get _mediaIds => widget.listArgs?.mediaIds;

  bool get _hasPrevious => _mediaIds != null && _currentIndex > 0;

  bool get _hasNext =>
      _mediaIds != null && _currentIndex < _mediaIds!.length - 1;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.listArgs?.currentIndex ?? 0;
    _listenToPlayer();
    _fetchAndPlay();
  }

  int get _currentMediaId =>
      _mediaIds != null &&
          _currentIndex >= 0 &&
          _currentIndex < _mediaIds!.length
      ? _mediaIds![_currentIndex]
      : widget.mediaId;

  Future<void> _fetchAndPlay() async {
    await _loadMediaById(_currentMediaId);
  }

  Future<void> _loadMediaById(int id) async {
    setState(() {
      _errorMessage = null;
      _isLoading = true;
      _media = null;
    });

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

    setState(() => _media = media);
    await _initAudio();
  }

  Future<void> _goToPrevious() async {
    if (!_hasPrevious) return;
    setState(() => _currentIndex--);
    await _loadMediaById(_currentMediaId);
  }

  Future<void> _goToNext() async {
    if (!_hasNext) return;
    setState(() => _currentIndex++);
    await _loadMediaById(_currentMediaId);
  }

  bool _isLiking = false;

  Future<void> _toggleLike() async {
    final media = _media;
    if (media == null || _isLiking) return;
    setState(() => _isLiking = true);
    final result = await locator<MediaRepository>().toggleLike(media.id);
    if (!mounted) return;
    setState(() => _isLiking = false);
    if (result.isSuccess && result.data != null) {
      setState(() {
        _media = media.copyWith(
          likeCount: result.data!.likeCount,
          isLiked: result.data!.isLiked,
        );
      });
    }
  }

  Future<void> _initAudio() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
    } catch (_) {}

    await _loadSource();
  }

  Future<void> _loadSource() async {
    final media = _media;

    if (media == null || media.streamUrl.isEmpty) {
      setState(() {
        _errorMessage = 'No stream URL';
        _isLoading = false;
      });
      return;
    }

    try {
      await _player.setUrl(media.streamUrl);
      setState(() => _isLoading = false);
    } on MissingPluginException {
      setState(() {
        _errorMessage = 'Audio plugin not loaded. Stop the app and run again.';
        _isLoading = false;
      });
    } on PlayerException catch (e) {
      setState(() {
        _errorMessage = e.message ?? 'Failed to load audio';
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _errorMessage = 'Failed to load audio';
        _isLoading = false;
      });
    }
  }

  void _listenToPlayer() {
    _positionSubscription = _player.positionStream.listen(
      (p) => setState(() => _position = p),
    );

    _durationSubscription = _player.durationStream.listen(
      (d) => setState(() => _duration = d),
    );

    _playerStateSubscription = _player.playerStateStream.listen(
      (_) => setState(() {}),
    );

    _errorSubscription = _player.errorStream.listen(
      (e) => setState(() {
        _errorMessage = e.message;
      }),
    );
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _playerStateSubscription?.cancel();
    _errorSubscription?.cancel();
    _player.dispose();
    super.dispose();
  }

  void _playPause() {
    _player.playing ? _player.pause() : _player.play();
  }

  void _seekTo(Duration position) => _player.seek(position);

  String _formatDuration(Duration? d) {
    if (d == null) return '--:--';
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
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
        actions: const [AppLogo(), SizedBox(width: 12)],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF8F9FF), Color(0xFFEFF1FF)],
          ),
        ),
        child: SafeArea(
          child: _errorMessage != null
              ? _buildError(context)
              : _isLoading || _media == null
              ? const Center(child: CircularProgressIndicator())
              : _buildPlayer(),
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
    } else if (_errorMessage == 'Failed to load audio') {
      display = l10n.error_load_audio;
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
          ],
        ),
      ),
    );
  }

  Widget _buildPlayer() {
    final duration = _duration ?? Duration.zero;
    final totalSec = duration.inSeconds;
    final positionSec = totalSec > 0 ? _position.inSeconds / totalSec : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        children: [
          const SizedBox(height: 20),
          _buildArtwork(),
          const SizedBox(height: 32),

          /// TITLE + CATEGORY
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
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                _media!.category!.title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),

          const SizedBox(height: 28),
          _buildStats(),
          const SizedBox(height: 32),

          /// PROGRESS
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
              value: positionSec.clamp(0.0, 1.0),
              onChanged: totalSec > 0
                  ? (v) => _seekTo(Duration(seconds: (v * totalSec).round()))
                  : null,
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDuration(_position),
                style: const TextStyle(fontSize: 12, color: AppColors.textHint),
              ),
              Text(
                _formatDuration(_duration),
                style: const TextStyle(fontSize: 12, color: AppColors.textHint),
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: _hasPrevious ? _goToPrevious : null,
          icon: Icon(
            Icons.skip_previous_rounded,
            size: 40,
            color: _hasPrevious ? AppColors.primary : AppColors.textHint,
          ),
        ),
        const SizedBox(width: 16),
        _buildPlayPauseButton(),
        const SizedBox(width: 16),
        IconButton(
          onPressed: _hasNext ? _goToNext : null,
          icon: Icon(
            Icons.skip_next_rounded,
            size: 40,
            color: _hasNext ? AppColors.primary : AppColors.textHint,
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
      child: Center(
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
    final isLoading =
        processingState == ProcessingState.loading ||
        processingState == ProcessingState.buffering;

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withOpacity(0.85)],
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
          onTap: isLoading ? null : _playPause,
          child: SizedBox(
            width: 84,
            height: 84,
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
                      _player.playing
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
  const _StatChip({required this.icon, required this.value});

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
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
