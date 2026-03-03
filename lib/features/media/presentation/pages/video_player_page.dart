import 'dart:async';

import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/storage/secure_storage.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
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

    final result =
    await locator<MediaRepository>().getMediaItem(widget.mediaId);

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
      );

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

  @override
  void dispose() {
    _timeoutTimer?.cancel();
    _chewieController?.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = _media?.title ?? 'Video';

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
            colors: [
              Color(0xFFF8F9FF),
              Color(0xFFEFF1FF),
            ],
          ),
        ),
        child: SafeArea(child: _buildBody()),
      ),
    );
  }

  Widget _buildBody() {
    if (_errorMessage != null) return _buildError();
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
                )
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

        const SizedBox(height: 32),

        /// CONTENT CARD
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius:
              BorderRadius.vertical(top: Radius.circular(32)),
            ),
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
                  const SizedBox(height: 8),
                  if (_media!.category != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color:
                        AppColors.primary.withOpacity(0.08),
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
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      _StatChip(
                        icon: Icons.visibility_outlined,
                        value: _media!.viewCount.toString(),
                      ),
                      const SizedBox(width: 16),
                      _StatChip(
                        icon: Icons.favorite_border_rounded,
                        value: _media!.likeCount.toString(),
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

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded,
                size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(
              _errorMessage ?? 'Error',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _fetchAndPlay,
              child: const Text('Retry'),
            ),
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
      padding:
      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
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