import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Wraps [child] in a shimmer effect using app theme colors.
class ShimmerSkeleton extends StatelessWidget {
  const ShimmerSkeleton({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.divider,
      highlightColor: AppColors.card,
      child: child,
    );
  }
}

/// Shimmer placeholder for a slider/carousel (e.g. MediaSliderWidget, banner).
/// Uses [aspectRatio] to match the loaded carousel (e.g. 1/1 for media, 2/1 for banner).
class ShimmerSliderPlaceholder extends StatelessWidget {
  const ShimmerSliderPlaceholder({
    super.key,
    required this.aspectRatio,
    this.borderRadius,
  });

  final double aspectRatio;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return ShimmerSkeleton(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = width / aspectRatio;
          return Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: borderRadius ?? BorderRadius.circular(12),
            ),
          );
        },
      ),
    );
  }
}

/// A simple rounded rectangle placeholder for shimmer.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  final double width;
  final double height;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: borderRadius ?? BorderRadius.circular(8),
      ),
    );
  }
}

/// Shimmer placeholder mimicking article list rows (image + title lines).
class ShimmerArticleListPlaceholder extends StatelessWidget {
  const ShimmerArticleListPlaceholder({
    super.key,
    this.itemCount = 5,
    this.itemHeight = 110,
    this.padding = const EdgeInsets.all(16),
    this.separatorHeight = 12,
  });

  final int itemCount;
  final double itemHeight;
  final EdgeInsets padding;
  final double separatorHeight;

  @override
  Widget build(BuildContext context) {
    return ShimmerSkeleton(
      child: ListView.separated(
        padding: padding,
        itemCount: itemCount,
        separatorBuilder: (_, __) => SizedBox(height: separatorHeight),
        itemBuilder: (_, __) => _buildRow(context),
      ),
    );
  }

  Widget _buildRow(BuildContext context) {
    return Container(
      height: itemHeight,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ShimmerBox(
            width: (itemHeight - 0) * (12 / 9),
            height: itemHeight,
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(16),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: double.infinity, height: 14),
                const SizedBox(height: 8),
                ShimmerBox(width: double.infinity, height: 14),
                const SizedBox(height: 8),
                ShimmerBox(width: 120, height: 14),
              ],
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
    );
  }
}

/// Shimmer placeholder for a 2-column grid of cards (image + title).
class ShimmerGridPlaceholder extends StatelessWidget {
  const ShimmerGridPlaceholder({
    super.key,
    this.itemCount = 6,
    this.crossAxisCount = 2,
    this.childAspectRatio = 1.05,
    this.padding = const EdgeInsets.all(16),
    this.spacing = 12,
    this.shrinkWrap = false,
    this.physics,
  });

  final int itemCount;
  final int crossAxisCount;
  final double childAspectRatio;
  final EdgeInsets padding;
  final double spacing;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    return ShimmerSkeleton(
      child: GridView.builder(
        padding: padding,
        shrinkWrap: shrinkWrap,
        physics: shrinkWrap
            ? (physics ?? const NeverScrollableScrollPhysics())
            : physics,
        itemCount: itemCount,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: spacing,
          crossAxisSpacing: spacing,
          childAspectRatio: childAspectRatio,
        ),
        itemBuilder: (_, __) => Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ShimmerBox(
                  width: double.infinity,
                  height: double.infinity,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: ShimmerBox(width: double.infinity, height: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shimmer for a taller grid (e.g. subcategory cards with image + overlay title).
class ShimmerGridTallPlaceholder extends StatelessWidget {
  const ShimmerGridTallPlaceholder({
    super.key,
    this.itemCount = 6,
    this.childAspectRatio = 1.15,
    this.padding = const EdgeInsets.all(16),
  });

  final int itemCount;
  final double childAspectRatio;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ShimmerSkeleton(
      child: GridView.builder(
        padding: padding,
        itemCount: itemCount,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: childAspectRatio,
        ),
        itemBuilder: (_, __) => Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: ShimmerBox(
                  width: double.infinity,
                  height: double.infinity,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: ShimmerBox(width: double.infinity, height: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shimmer for horizontal strip (e.g. category chips).
class ShimmerHorizontalStripPlaceholder extends StatelessWidget {
  const ShimmerHorizontalStripPlaceholder({
    super.key,
    this.height = 50,
    this.chipCount = 6,
    this.padding = const EdgeInsets.all(3),
  });

  final double height;
  final int chipCount;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ShimmerSkeleton(
      child: SizedBox(
        height: height,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: padding,
          itemCount: chipCount,
          itemBuilder: (_, __) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: ShimmerBox(width: 80, height: 32),
          ),
        ),
      ),
    );
  }
}

/// Shimmer for horizontal row of article cards (e.g. new articles on home).
class ShimmerArticleRowPlaceholder extends StatelessWidget {
  const ShimmerArticleRowPlaceholder({
    super.key,
    this.height = 140,
    this.cardCount = 3,
  });

  final double height;
  final int cardCount;

  @override
  Widget build(BuildContext context) {
    return ShimmerSkeleton(
      child: SizedBox(
        height: height,
        child: Row(
          children: List.generate(
            cardCount,
            (_) => Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: ShimmerBox(
                          width: double.infinity,
                          height: double.infinity,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: ShimmerBox(width: double.infinity, height: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shimmer for main categories grid on home (horizontal row of larger cards).
class ShimmerMainCategoriesPlaceholder extends StatelessWidget {
  const ShimmerMainCategoriesPlaceholder({
    super.key,
    this.height = 140,
    this.cardCount = 3,
  });

  final double height;
  final int cardCount;

  @override
  Widget build(BuildContext context) {
    // Используем тот же дизайн, что и для ShimmerArticleRowPlaceholder,
    // чтобы скелетон нижних разделов выглядел так же, как для новых статей.
    return ShimmerArticleRowPlaceholder(height: height, cardCount: cardCount);
  }
}

/// Shimmer for profile/user page (card with info lines).
class ShimmerProfilePlaceholder extends StatelessWidget {
  const ShimmerProfilePlaceholder({
    super.key,
    this.lineCount = 8,
    this.padding = const EdgeInsets.all(16),
  });

  final int lineCount;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ShimmerSkeleton(
      child: ListView(
        padding: padding,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: List.generate(
                lineCount,
                (_) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      ShimmerBox(width: 100, height: 14),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ShimmerBox(width: double.infinity, height: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
