import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/ui/app_scaffold.dart';

class SectionsPage extends StatelessWidget {
  const SectionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = _mockSections;

    return AppScaffold(
      title: 'Makalalar',
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.05, // визуально ближе к макету
        ),
        itemBuilder: (context, index) {
          final item = items[index];

          return InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              context.push(
                '/sections/${item.id}?title=${Uri.encodeComponent(item.title)}',
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Expanded(
                    child:

                    ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: ImageWithShimmer(imageUrl: '', width: double.infinity, height: 80)),
                    // Container(
                    //   width: double.infinity,
                    //   margin: const EdgeInsets.all(12),
                    //   decoration: BoxDecoration(
                    //     color: AppColors.bannerBackground,
                    //     borderRadius: BorderRadius.circular(12),
                    //   ),
                    //   child: const Center(child: Text('surat')),
                    // ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Text(
                      item.title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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

class _SectionItem {
  final String id;
  final String title;
  const _SectionItem(this.id, this.title);
}

const _mockSections = <_SectionItem>[
  _SectionItem('pregnancy', 'Göwrelilik döwri'),
  _SectionItem('newborn', 'Bäbeklik döwri'),
  _SectionItem('0_1', '0-1 ýaş çagalar'),
  _SectionItem('1_3', '1-3 ýaş çagalar'),
  _SectionItem('feeding', 'Prikorm'),
  _SectionItem('symptoms', 'alamatlar'),
  _SectionItem('calculator', 'kalkulyator'),
  _SectionItem('diseases', 'keseller'),
];
