import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_image.dart';
import 'package:baby_care/core/ui/widgets/shimmer_skeleton.dart';
import 'package:baby_care/features/articles/data/models/category_dto.dart';
import 'package:baby_care/features/home/presentation/state/home_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:baby_care/l10n/error_message_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

const double _categoryRowHeight = 165;
const double _categoryTileWidth = 124;

class HomeMainCategories extends StatefulWidget {
  const HomeMainCategories({super.key});

  @override
  State<HomeMainCategories> createState() => _HomeMainCategoriesState();
}

class _HomeMainCategoriesState extends State<HomeMainCategories> {
  @override
  void initState() {
    super.initState();
    context.read<HomeCubit>().loadMainCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            AppLocalizations.of(context)!.free_sections,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 4),
        BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            if (state.mainCategoriesStatus == MainCategoriesStatus.loading &&
                state.mainCategories.isEmpty) {
              return const SizedBox(
                height: _categoryRowHeight,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: ShimmerMainCategoriesPlaceholder(height: 140),
                ),
              );
            }

            if (state.mainCategoriesStatus == MainCategoriesStatus.failure &&
                state.mainCategories.isEmpty) {
              final l10n = AppLocalizations.of(context)!;
              final text = state.mainCategoriesErrorType != null
                  ? l10n.errorForType(state.mainCategoriesErrorType)
                  : l10n.error_load_categories;

              return SizedBox(
                height: _categoryRowHeight,
                child: Center(
                  child: Text(
                    text,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              );
            }

            final categories = state.mainCategories;
            if (categories.isEmpty) {
              return const SizedBox.shrink();
            }

            return SizedBox(
              height: _categoryRowHeight,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  return SizedBox(
                    width: _categoryTileWidth,
                    child: _MainCategoryTile(category: categories[index]),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

class _MainCategoryTile extends StatelessWidget {
  const _MainCategoryTile({required this.category});

  final ArticleCategoryModel category;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        if (category.hasSubCat) {
          context.push(
            '/sections/${category.id}?title=${Uri.encodeComponent(category.title)}',
          );
        } else {
          context.push(
            '/articles?categoryId=${category.id}&title=${Uri.encodeComponent(category.title)}',
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.bannerBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ImageWithShimmer(
                imageUrl: category.image,
                width: double.infinity,
                height: 90,
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                category.title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
