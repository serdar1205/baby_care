import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_image.dart';
import 'package:baby_care/core/ui/widgets/shimmer_skeleton.dart';
import 'package:baby_care/features/articles/presentation/state/articles/articles_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/ui/app_scaffold.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

class ArticlesListPage extends StatefulWidget {
  final String categoryId;
  final String title;

  const ArticlesListPage({
    super.key,
    required this.categoryId,
    required this.title,
  });

  @override
  State<ArticlesListPage> createState() => _ArticlesListPageState();
}

class _ArticlesListPageState extends State<ArticlesListPage> {
  late final int _id;

  @override
  void initState() {
    super.initState();
    _id = int.tryParse(widget.categoryId) ?? 0;
    context.read<ArticlesCubit>().load(_id);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: widget.title,
      child: BlocBuilder<ArticlesCubit, ArticlesState>(
        builder: (context, state) {
          if (state is ArticlesLoading) {
            return const ShimmerArticleListPlaceholder();
          }

          if (state is ArticlesError) {
            final l10n = AppLocalizations.of(context)!;
            final text = l10n.error_message;
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(text, textAlign: TextAlign.center),
              ),
            );
          }

          if (state is ArticlesEmpty) {
            return Center(
              child: Text(AppLocalizations.of(context)!.articles_empty),
            );
          }

          if (state is ArticlesLoaded) {
            final items = state.items;

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final a = items[index];

                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    context.push(
                      '/articles/${a.id}?title=${Uri.encodeComponent(widget.title)}',
                    );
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
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: AspectRatio(
                            aspectRatio: 9 / 9,
                            child: ClipRRect(
                              borderRadius: const BorderRadius.horizontal(
                                left: Radius.circular(16),
                              ),
                              child: ImageWithShimmer(
                                imageUrl: a.images.isNotEmpty
                                    ? a.images.first.image
                                    : '',
                                width: double.infinity,
                                height: double.infinity,
                              ),
                            ),
                          ),
                        ),
                        //
                        // const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            a.title,
                            style: Theme.of(context).textTheme.titleMedium,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ),
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
