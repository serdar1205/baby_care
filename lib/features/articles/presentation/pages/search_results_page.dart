import 'package:baby_care/core/ui/app_scaffold.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_image.dart';
import 'package:baby_care/features/articles/data/models/article_details_dto.dart';
import 'package:baby_care/features/articles/presentation/state/search/search_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SearchResultsPage extends StatelessWidget {
  const SearchResultsPage({super.key, required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: query.isEmpty ? 'Gözleg' : 'Gözleg: $query',
      child: BlocBuilder<SearchCubit, SearchState>(
        builder: (context, state) {
          if (state.status == SearchStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == SearchStatus.failure) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  state.errorMessage ?? 'Error',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (state.status == SearchStatus.empty) {
            return const Center(child: Text('Netije tapylmady'));
          }

          if (state.status == SearchStatus.success && state.items.isNotEmpty) {
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final a = state.items[index];
                return _SearchResultItem(article: a);
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _SearchResultItem extends StatelessWidget {
  const _SearchResultItem({required this.article});

  final ArticleModel article;

  @override
  Widget build(BuildContext context) {
    final title = article.title ?? '';
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        if (article.id != null) {
          context.push(
            '/articles/${article.id}?title=${Uri.encodeComponent(title)}',
          );
        }
      },
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            AspectRatio(
              aspectRatio: 12 / 9,
              child: ClipRRect(
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(16),
                ),
                child: ImageWithShimmer(
                  imageUrl: article.image,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}
