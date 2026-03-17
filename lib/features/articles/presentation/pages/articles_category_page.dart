import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_image.dart';
import 'package:baby_care/core/ui/widgets/shimmer_skeleton.dart';
import 'package:baby_care/features/articles/presentation/pages/subcategory_page.dart' show CategoryCard;
import 'package:baby_care/features/articles/presentation/state/article_category/article_category_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:baby_care/l10n/error_message_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/ui/app_scaffold.dart';

//todo 1
class ArticlesCategoryPage extends StatefulWidget {
  const ArticlesCategoryPage({super.key});

  @override
  State<ArticlesCategoryPage> createState() => _ArticlesCategoryPageState();
}

class _ArticlesCategoryPageState extends State<ArticlesCategoryPage> {
  @override
  void initState() {
    super.initState();
    context.read<ArticleCategoriesCubit>().loadArticleCategories();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<ArticleCategoriesCubit>().loadArticleCategories();
      },
      child: AppScaffold(
        title: AppLocalizations.of(context)!.articles_category_title,
        child: BlocBuilder<ArticleCategoriesCubit, ArticleCategoriesState>(
          builder: (context, state) {
            if (state is ArticleCategoriesLoading) {
              return const ShimmerGridPlaceholder(childAspectRatio: 1.05);
            }

            if (state is ArticleCategoriesError) {
              final l10n = AppLocalizations.of(context)!;
              final text = l10n.errorForType(state.errorType);
              return Center(child: Text(text));
            }

            if (state is ArticleCategoriesLoaded) {
              final items = state.categories;

              return GridView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.05,
                ),
                itemBuilder: (context, index) {
                  final item = items[index];

                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      if (item.hasSubCat) {
                        context.push(
                          '/sections/${item.id}?title=${Uri.encodeComponent(item.title)}',
                        );
                      } else {
                        context.push(
                          '/articles?categoryId=${item.id}&title=${Uri.encodeComponent(item.title)}',
                        );
                      }
                    },
                    child: CategoryCard(title: item.title, image: item.image),
                  );
                },
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }
}

// class CategoryCard extends StatelessWidget {
//   const CategoryCard({super.key, required this.title, required this.image});
//
//   final String image;
//   final String title;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.card,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: AppColors.border),
//       ),
//       child: Column(
//         children: [
//           Expanded(
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(12),
//               child: ImageWithShimmer(
//                 imageUrl: image,
//                 width: double.infinity,
//                 height: 80,
//               ),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
//             child: Text(
//               title,
//               textAlign: TextAlign.center,
//               style: Theme.of(context).textTheme.titleMedium,
//               maxLines: 2,
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
