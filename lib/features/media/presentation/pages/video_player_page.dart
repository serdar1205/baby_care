import 'dart:async';

import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/storage/secure_storage.dart';
import 'package:baby_care/core/ui/app_scaffold.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:baby_care/core/ui/widgets/app_logo.dart';
import 'package:baby_care/features/media/data/media_repository.dart';
import 'package:baby_care/features/media/data/models/media_file_model.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerPage extends StatefulWidget {
  const VideoPlayerPage({super.key, required this.mediaId});
  final int mediaId;

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  MediaFileModel? _media;
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  Timer? _timeoutTimer;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchAndPlay();
  }

  Future<void> _fetchAndPlay() async {
    setState(() {
      _errorMessage = null;
      _isLoading = true;
      _media = null;
    });

    final result = await locator<MediaRepository>().getMediaItem(
      widget.mediaId,
    );

    if (!mounted) return;

    if (result.isFailure) {
      setState(() {
        _errorMessage = result.error?.message ?? 'Failed to load media';
        _isLoading = false;
      });
      return;
    }

    final media = result.data;
    if (media == null || media.streamUrl.isEmpty) {
      setState(() {
        _errorMessage = media == null ? 'Media not found' : 'No stream URL';
        _isLoading = false;
      });
      return;
    }

    setState(() => _media = media);
    await _initVideo(media.streamUrl);
  }

  Future<void> _initVideo(String videoUrl) async {
    _timeoutTimer?.cancel();

    try {
      final token = await locator<SecureStorage>().getAccessToken();
      final headers = <String, String>{
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final vc = VideoPlayerController.networkUrl(
        Uri.parse(videoUrl),
        httpHeaders: headers,
      );

      await vc.initialize();

      if (!mounted) {
        vc.dispose();
        return;
      }

      final cc = ChewieController(
        videoPlayerController: vc,
        autoPlay: true,
        looping: false,
        allowFullScreen: true,
        allowMuting: true,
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
      vc.addListener(() {
        if (vc.value.isInitialized &&
            !vc.value.isPlaying &&
            !vc.value.isBuffering &&
            vc.value.position >= vc.value.duration) {
          vc.seekTo(Duration.zero);
        }
      });

      _chewieController?.dispose();
      _videoController?.dispose();

      _videoController = vc;
      _chewieController = cc;

      setState(() => _isLoading = false);
    } catch (_) {
      _chewieController?.dispose();
      _videoController?.dispose();
      _chewieController = null;
      _videoController = null;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load video';
      });
    }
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

  @override
  void dispose() {
    _timeoutTimer?.cancel();
    _chewieController?.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = _media?.title ?? l10n.media_video;

    return AppScaffold(
   title: title,
      child: SafeArea(child: _buildBody()),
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

        /// VIDEO CARD
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 30,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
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
                              Colors.black.withOpacity(0.35),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        /// CONTENT CARD
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            // decoration: const BoxDecoration(
            //   color: Colors.white,
            //   borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            // ),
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
                    ),
                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [

                      _StatChip(
                        icon: Icons.visibility_outlined,
                        value: _media!.viewCount.toString(),
                      ),
                      const SizedBox(width: 16),
                      InkWell(
                        onTap: _isLiking ? null : _toggleLike,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _media!.isLiked
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 18,
                                  color: _media!.isLiked
                                      ? AppColors.accentPink
                                      : AppColors.primary,
                                ),
                                const SizedBox(width: 6),
                                if (_isLiking)
                                  const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                else
                                  Text(
                                    _media!.likeCount.toString(),
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),

                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),

                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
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

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.value});

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),      decoration: BoxDecoration(
        color: Colors.grey.shade100,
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
