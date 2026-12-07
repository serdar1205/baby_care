import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/app_logo.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

/// Arguments for the article audio player route.
class ArticleAudioPlayerArgs {
  const ArticleAudioPlayerArgs({required this.audioUrl, required this.title});

  final String audioUrl;
  final String title;
}

class ArticleAudioPlayerPage extends StatefulWidget {
  const ArticleAudioPlayerPage({
    super.key,
    required this.audioUrl,
    required this.title,
  });

  final String audioUrl;
  final String title;

  @override
  State<ArticleAudioPlayerPage> createState() => _ArticleAudioPlayerPageState();
}

class _ArticleAudioPlayerPageState extends State<ArticleAudioPlayerPage> {
  final AudioPlayer _player = AudioPlayer();

  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<PlayerState>? _playerStateSubscription;

  Duration _position = Duration.zero;
  Duration? _duration;
  bool _isLoading = true;
  bool _isChangingSource = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _listenToPlayer();
    unawaited(_loadAndPlay());
  }

  Future<void> _loadAndPlay() async {
    if (!mounted) return;

    setState(() {
      _errorMessage = null;
      _isLoading = true;
      _isChangingSource = true;
      _position = Duration.zero;
      _duration = null;
    });

    try {
      try {
        await _player.stop();
      } catch (_) {}

      if (widget.audioUrl.isEmpty) {
        if (!mounted) return;
        setState(() {
          _errorMessage = 'No stream URL';
          _isLoading = false;
        });
        return;
      }

      try {
        final session = await AudioSession.instance;
        await session.configure(const AudioSessionConfiguration.music());
      } catch (_) {}

      try {
        await _player.setUrl(widget.audioUrl);

        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _errorMessage = null;
          _duration = _player.duration;
          _position = Duration.zero;
        });
      } on MissingPluginException {
        if (!mounted) return;
        setState(() {
          _errorMessage =
              'Audio plugin not loaded. Stop the app and run again.';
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
    } finally {
      if (!mounted) return;
      setState(() {
        _isChangingSource = false;
      });
    }
  }

  void _listenToPlayer() {
    _positionSubscription = _player.positionStream.listen((p) {
      if (!mounted) return;
      setState(() => _position = p);
    });

    _durationSubscription = _player.durationStream.listen((d) {
      if (!mounted) return;
      setState(() => _duration = d);
    });

    _playerStateSubscription = _player.playerStateStream.listen((_) {
      if (!mounted) return;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _playerStateSubscription?.cancel();
    unawaited(_player.dispose());
    super.dispose();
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

  Future<void> _seekTo(Duration position) async {
    final duration = _duration ?? Duration.zero;
    final safe = position < Duration.zero
        ? Duration.zero
        : (position > duration ? duration : position);
    await _player.seek(safe);
  }

  Future<void> _seekBackward10() async {
    await _seekTo(_position - const Duration(seconds: 10));
  }

  Future<void> _seekForward10() async {
    await _seekTo(_position + const Duration(seconds: 10));
  }

  Future<void> _restart() async {
    await _player.seek(Duration.zero);
    if (!_player.playing &&
        _player.processingState != ProcessingState.loading &&
        _player.processingState != ProcessingState.buffering) {
      unawaited(_player.play());
    }
  }

  Future<void> _toggleRepeatOne() async {
    final nextMode = _player.loopMode == LoopMode.one
        ? LoopMode.off
        : LoopMode.one;
    await _player.setLoopMode(nextMode);
    if (!mounted) return;
    setState(() {});
  }

  String _formatDuration(Duration? d) {
    if (d == null) return '--:--';

    final hours = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');

    if (hours > 0) {
      return '$hours:$m:$s';
    }

    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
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
          widget.title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        actions: const [AppLogo(), SizedBox(width: 12)],
      ),
      body: SafeArea(
        child: _errorMessage != null
            ? _buildError(context)
            : _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _buildPlayer(),
      ),
    );
  }

  Widget _buildError(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    String display;
    if (_errorMessage == null || _errorMessage == 'Error') {
      display = l10n.error_message;
    } else if (_errorMessage == 'No stream URL') {
      display = l10n.error_no_stream_url;
    } else if (_errorMessage == 'Failed to load audio' ||
        _errorMessage == 'Failed to play audio') {
      display = l10n.error_load_audio;
    } else {
      display = _errorMessage!;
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
            const SizedBox(height: 24),
            TextButton.icon(
              onPressed: _loadAndPlay,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n.retry),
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
          Text(
            widget.title,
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
          const SizedBox(height: 28),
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
              onChanged: totalSec > 0 && !_isChangingSource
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
    final loopMode = _player.loopMode;
    final repeatColor = loopMode == LoopMode.one
        ? AppColors.primary
        : AppColors.textHint;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 360;

        final sideIconSize = compact ? 26.0 : 28.0;
        final seekIconSize = compact ? 30.0 : 34.0;
        final playButtonSize = compact ? 62.0 : 74.0;
        final playIconSize = compact ? 32.0 : 36.0;
        final gapSmall = compact ? 4.0 : 8.0;
        final gapLarge = compact ? 8.0 : 16.0;

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  onPressed: _isChangingSource ? null : _toggleRepeatOne,
                  icon: Icon(
                    loopMode == LoopMode.one
                        ? Icons.repeat_one_rounded
                        : Icons.repeat_rounded,
                    size: sideIconSize,
                    color: repeatColor,
                  ),
                ),
              ),
            ),
            SizedBox(width: gapSmall),
            Flexible(
              child: Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  onPressed: _isChangingSource ? null : _seekBackward10,
                  icon: Icon(
                    Icons.replay_10_rounded,
                    size: seekIconSize,
                    color: _isChangingSource
                        ? AppColors.textHint
                        : AppColors.primary,
                  ),
                ),
              ),
            ),
            SizedBox(width: gapLarge),
            _buildPlayPauseButton(size: playButtonSize, iconSize: playIconSize),
            SizedBox(width: gapLarge),
            Flexible(
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: _isChangingSource ? null : _seekForward10,
                  icon: Icon(
                    Icons.forward_10_rounded,
                    size: seekIconSize,
                    color: _isChangingSource
                        ? AppColors.textHint
                        : AppColors.primary,
                  ),
                ),
              ),
            ),
            SizedBox(width: gapSmall),
            Flexible(
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: _isChangingSource ? null : _restart,
                  icon: Icon(
                    Icons.restart_alt_rounded,
                    size: sideIconSize,
                    color: _isChangingSource
                        ? AppColors.textHint
                        : AppColors.primary,
                  ),
                ),
              ),
            ),
          ],
        );
      },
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
            AppColors.primary.withValues(alpha: 0.15),
            AppColors.primary.withValues(alpha: 0.05),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: const Center(
        child: Icon(
          Icons.headphones_rounded,
          size: 64,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildPlayPauseButton({double size = 84, double iconSize = 36}) {
    final processingState = _player.processingState;
    final isBusy =
        _isLoading ||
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
            AppColors.primary.withValues(alpha: 0.85),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.4),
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
            width: size,
            height: size,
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
                      size: iconSize,
                      color: Colors.white,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
