import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_image.dart';
import 'package:flutter/material.dart';

class SliderImage extends StatelessWidget {
  const SliderImage({
    super.key,
    required this.image,
    required this.bookTitle,
    required this.description,
    //  required this.body,
  });

  final String image;
  final String bookTitle;
  final String description;
  //final String body;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      //margin: const EdgeInsets.symmetric(horizontal: 20),
      width: MediaQuery.of(context).size.width,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          children: [
            ImageWithShimmer(
              imageUrl: image,
              width: double.infinity,
              height: double.infinity,
            ),

            Positioned(
              bottom: 35,
              right: 10,
              left: 10,
              child: Container(
                alignment: Alignment.bottomCenter,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      bookTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 30,
                        color: AppColors.card,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 25,
                        color: AppColors.card,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Text(
                    //   body,
                    //   style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    //         color: AppColors.white,
                    //         fontWeight: FontWeight.w400,
                    //       ),
                    // ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
