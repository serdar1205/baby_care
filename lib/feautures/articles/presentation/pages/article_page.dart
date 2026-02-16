import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/ui/app_scaffold.dart';

class ArticlesListPage extends StatelessWidget {
  final String categoryId;
  final String title;

  const ArticlesListPage({
    super.key,
    required this.categoryId,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final items = _mockArticles(categoryId);

    return AppScaffold(
      title: title,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final a = items[index];

          return InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              context.push('/article/${a.id}?title=${Uri.encodeComponent(a.title)}');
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
                  Container(
                    width: 140,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.bannerBackground,
                      borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
                    ),
                    child: Center(
                      child: Text(a.isVideo ? 'video' : 'surat'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      a.title,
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
