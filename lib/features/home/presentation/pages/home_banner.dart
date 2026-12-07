import 'package:baby_care/core/ui/widgets/banner_slider.dart';
import 'package:baby_care/core/ui/widgets/shimmer_skeleton.dart';
import 'package:baby_care/features/banner/banner_cubit/banner_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ImageSliderWidget extends StatelessWidget {
  const ImageSliderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const BannerByTypeWidget(type: 'first', aspectRatio: 2 / 1);
  }
}

// class BottomSliderWidget extends StatelessWidget {
//   const BottomSliderWidget({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return const BannerByTypeWidget(type: 'second', aspectRatio: 2 / 1);
//   }
// }

class MediaSliderWidget extends StatelessWidget {
  const MediaSliderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const BannerByTypeWidget(type: 'third', aspectRatio: 1 / 1);
  }
}

class BannerByTypeWidget extends StatefulWidget {
  final String type;
  final double aspectRatio;

  const BannerByTypeWidget({
    super.key,
    required this.type,
    required this.aspectRatio,
  });

  @override
  State<BannerByTypeWidget> createState() => _BannerByTypeWidgetState();
}

class _BannerByTypeWidgetState extends State<BannerByTypeWidget> {
  @override
  void initState() {
    super.initState();
    // важно: не locator<BannerCubit>(), а cubit из контекста
    context.read<BannerCubit>().load(widget.type);
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<BannerCubit, BannerState, BannerSlice>(
      selector: (state) => state.slice(widget.type),
      builder: (context, slice) {
        if (slice.status == LoadStatus.loading) {
          return ShimmerSliderPlaceholder(aspectRatio: widget.aspectRatio);
        }

        if (slice.status == LoadStatus.failure) {
          return ShimmerSliderPlaceholder(aspectRatio: widget.aspectRatio);
        }

        if (slice.status == LoadStatus.success) {
          if (slice.items.isEmpty) {
            return ShimmerSliderPlaceholder(aspectRatio: widget.aspectRatio);
          }
          return CarouselSliderImage(
            bannerData: slice.items,
            aspectRatio: widget.aspectRatio,
          );
        }

        return ShimmerSliderPlaceholder(aspectRatio: widget.aspectRatio);
      },
    );
  }
}
