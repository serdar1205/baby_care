import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/ui/app_scaffold.dart';

class SectionGridPage extends StatelessWidget {
  final String sectionId;
  final String title;

  const SectionGridPage({
    super.key,
    required this.sectionId,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final categories = _mockCategoriesFor(sectionId);

    return AppScaffold(
      title: '$title bölümi',
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: categories.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.15,
        ),
        itemBuilder: (context, index) {
          final c = categories[index];

          return InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              context.push(
                '/articles?categoryId=${Uri.encodeComponent(c.id)}&title=${Uri.encodeComponent(c.title)}',
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      margin: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.bannerBackground,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(child: Text('surat')),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        c.title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CategoryItem {
  final String id;
  final String title;
  const _CategoryItem(this.id, this.title);
}

List<_CategoryItem> _mockCategoriesFor(String sectionId) {
  // Для примера: как на макете “Göwrelilik döwri”
  if (sectionId == 'pregnancy') {
    return const [
      _CategoryItem('preg_1', 'Papkalar 1-nji 3 aýlyk döwri'),
      _CategoryItem('preg_2', '2-nji 3 aýlyk döwri'),
      _CategoryItem('preg_3', '3-nji 3 aýlyk döwri'),
      _CategoryItem('preg_tips', 'peýdaly maslahatlar'),
      _CategoryItem('preg_birth', 'dogrum döwri'),
      _CategoryItem('preg_after', 'dogrumdan soňky dikeliş'),
    ];
  }

  // Остальные разделы — заглушка
  return const [
    _CategoryItem('cat_1', 'Kategoriýa 1'),
    _CategoryItem('cat_2', 'Kategoriýa 2'),
    _CategoryItem('cat_3', 'Kategoriýa 3'),
    _CategoryItem('cat_4', 'Kategoriýa 4'),
  ];
}
