import 'dart:async';

import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_image.dart';
import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class AdBannerCard extends StatefulWidget {
  const AdBannerCard({super.key, required this.images, required this.onTap});

  final List<String> images;
  final VoidCallback onTap;

  static const double aspectRatio = 2.2 / 1;
  static const Duration autoPlayInterval = Duration(seconds: 4);

  @override
  State<AdBannerCard> createState() => _AdBannerCardState();
}

class _AdBannerCardState extends State<AdBannerCard> {
  late final PageController _pageController;
  Timer? _autoPlayTimer;
  int _currentIndex = 0;
  bool _isPointerDown = false;

  bool get _hasMultipleImages => widget.images.length > 1;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startAutoPlay();
  }

  @override
  void didUpdateWidget(covariant AdBannerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.images.length != widget.images.length) {
      _currentIndex = 0;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
      _restartAutoPlay();
    }
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoPlay() {
    _autoPlayTimer?.cancel();
    if (!_hasMultipleImages) return;
    _autoPlayTimer = Timer.periodic(AdBannerCard.autoPlayInterval, (_) {
      if (!mounted || _isPointerDown || !_pageController.hasClients) return;
      final nextIndex = (_currentIndex + 1) % widget.images.length;
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    });
  }

  void _restartAutoPlay() {
    _autoPlayTimer?.cancel();
    _startAutoPlay();
  }

  void _onPointerDown(PointerDownEvent _) {
    _isPointerDown = true;
    _autoPlayTimer?.cancel();
  }

  void _onPointerUp(PointerUpEvent _) {
    _isPointerDown = false;
    _startAutoPlay();
  }

  void _onPointerCancel(PointerCancelEvent _) {
    _isPointerDown = false;
    _startAutoPlay();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    if (images.isEmpty) return const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.bannerBackground,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Listener(
            onPointerDown: _onPointerDown,
            onPointerUp: _onPointerUp,
            onPointerCancel: _onPointerCancel,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: widget.onTap,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: AdBannerCard.aspectRatio,
                  child: _hasMultipleImages
                      ? PageView.builder(
                          controller: _pageController,
                          itemCount: images.length,
                          onPageChanged: (index) {
                            setState(() => _currentIndex = index);
                          },
                          itemBuilder: (context, index) {
                            return _BannerImage(url: images[index]);
                          },
                        )
                      : _BannerImage(url: images.first),
                ),
              ),
            ),
          ),
        ),
        if (_hasMultipleImages) ...[
          const SizedBox(height: 8),
          Center(
            child: AnimatedSmoothIndicator(
              activeIndex: _currentIndex,
              count: images.length,
              effect: ExpandingDotsEffect(
                dotHeight: 8,
                dotWidth: 8,
                spacing: 6,
                dotColor: AppColors.textHint,
                activeDotColor: AppColors.primary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _BannerImage extends StatelessWidget {
  const _BannerImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return ImageWithShimmer(
      imageUrl: url,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
    );
  }
}
