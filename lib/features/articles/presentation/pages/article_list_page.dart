import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_image.dart';
import 'package:baby_care/features/articles/presentation/state/articles/articles_cubit.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/ui/app_scaffold.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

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
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ArticlesError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(state.message, textAlign: TextAlign.center),
              ),
            );
          }

          if (state is ArticlesEmpty) {
            return const Center(child: Text('Пока нет статей'));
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
                      '/articles/${a.id}?title=${Uri.encodeComponent(a.title ?? '')}',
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
                        AspectRatio(
                          aspectRatio: 12 / 9,
                          child: ClipRRect(
                            borderRadius: const BorderRadius.horizontal(
                              left: Radius.circular(16),
                            ),
                            child: ImageWithShimmer(
                              imageUrl: a.image,
                              width: double.infinity,
                              height: double.infinity,
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            a.title ?? '',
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
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _ArticleItem {
  final String id;
  final String title;
  final bool isVideo;

  const _ArticleItem(this.id, this.title, {this.isVideo = false});
}

List<_ArticleItem> _mockArticles(String categoryId) {
  return const [
    _ArticleItem('a1', 'makalanyň ady', isVideo: true),
    _ArticleItem('a2', 'makalanyň ady'),
    _ArticleItem('a3', 'makalanyň ady'),
    _ArticleItem('a4', 'makalanyň ady'),
  ];
}
